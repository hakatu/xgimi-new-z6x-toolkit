import os, struct, gzip, sys, hashlib

unpacked = sys.argv[1]
out_boot = sys.argv[2]
SLOT = 0x119a800

INIT_APPEND = b"""
# --- root patch v6 ---
service xroot /sbin/busybox nc -ll -p 4242 -e /sbin/busybox sh
    class core
    user root
    group root shell
    oneshot

service xroot2 /sbin/busybox telnetd -p 4243 -l /sbin/busybox
    class core
    user root
    group root shell

on early-init
    setprop xgimi.probe6 early
    setprop service.adb.tcp.port 5555
    setprop service.adb.root 1
    chmod 0755 /sbin
    chmod 0755 /sbin/busybox
    start xroot
    start xroot2

on boot
    setprop xgimi.probe6 boot
    setprop persist.service.adb.enable 1
    setprop persist.sys.usb.config adb
    start adbd
    start xroot
    start xroot2
"""

def align4(n): return (4 - (n % 4)) % 4

b = open(os.path.join(unpacked, "boot.img"), "rb").read()
ks = struct.unpack_from("<I", b, 8)[0]
rs = struct.unpack_from("<I", b, 16)[0]
pg = struct.unpack_from("<I", b, 36)[0]
o = pg + ((ks + pg - 1) // pg) * pg
cpio = gzip.decompress(b[o:o+rs])

data = cpio
entries = []
off = 0
while True:
    assert data[off:off+6] == b"070701"
    f = [int(data[off+6+8*i: off+6+8*i+8], 16) for i in range(13)]
    namesize, fsize = f[11], f[6]
    name = data[off+110: off+110+namesize-1].decode(errors="replace")
    hdr = 110 + namesize
    bs = off + hdr + align4(hdr)
    entries.append([f, name, data[bs: bs+fsize]])
    off = bs + fsize
    off += align4(off)
    if name == "TRAILER!!!":
        break

for e in entries:
    if e[1] == "init.rc":
        assert b"root patch v6" not in e[2]
        e[2] += INIT_APPEND
        print("init.rc -> %d bytes" % len(e[2]))

buf = bytearray()
for f, name, body in entries:
    f[6] = len(body)
    nm = name.encode() + b"\x00"
    f[11] = len(nm)
    hdr = b"070701" + b"".join(b"%08X" % x for x in f[:12]) + b"00000000"
    buf += hdr + nm
    buf += b"\x00" * align4(len(hdr) + len(nm))
    buf += body
    buf += b"\x00" * align4(len(body))

tmp = out_boot + ".cpio.gz"
with open(tmp, "wb") as fh:
    with gzip.GzipFile(fileobj=fh, mode="wb", mtime=0, compresslevel=9) as g:
        g.write(bytes(buf))
gz = open(tmp, "rb").read()
os.remove(tmp)

area = SLOT - o
assert len(gz) <= area, "ramdisk too big"
print("cpio=%d gz=%d area=%d headroom=%d" % (len(buf), len(gz), area, area - len(gz)))

kernel = b[pg:pg+ks]
newrs = len(gz)

hdr = bytearray(b[:pg])
struct.pack_into("<I", hdr, 8, ks)
struct.pack_into("<I", hdr, 16, newrs)
newid = hashlib.sha1(kernel + gz + struct.pack("<I", ks) + struct.pack("<I", newrs)).digest()
hdr[580:588] = newid[:8]

out = bytearray(hdr)
out += kernel + b"\x00" * ((pg - ks % pg) % pg)
out += gz + b"\x00" * ((pg - newrs % pg) % pg)
out += b"\x00" * (SLOT - len(out))
assert len(out) == SLOT
open(out_boot, "wb").write(out)

chk = open(out_boot, "rb").read()
k2 = struct.unpack_from("<I", chk, 8)[0]
r2 = struct.unpack_from("<I", chk, 16)[0]
p2 = struct.unpack_from("<I", chk, 36)[0]
o2 = p2 + ((k2 + p2 - 1)//p2)*p2
c2 = gzip.decompress(chk[o2:o2+r2])
print("verify: size=%d ks=%d rs=%d cpio_ok=%s kernel_ok=%s nc=%s telnetd=%s probe=%s" % (
    len(chk), k2, r2, len(c2) == len(buf), chk[p2:p2+k2] == b[pg:pg+ks],
    b"nc -ll -p 4242" in c2, b"telnetd -p 4243" in c2, b"xgimi.probe6" in c2))
