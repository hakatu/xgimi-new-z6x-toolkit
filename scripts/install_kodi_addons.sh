#!/system/bin/sh
# Unpack Kodi add-on zips into Kodi's addons directory and fix ownership.
# Run on the device as root:
#   adb shell su -c 'sh /data/local/tmp/install_kodi_addons.sh'
#   adb shell su -c 'sh /data/local/tmp/install_kodi_addons.sh 10081 /data/local/tmp/kodi_zips'
#
# Kodi ignores add-ons it cannot read, so the chown matters as much as the unzip.

UID_KODI="${1:-10081}"
SRC="${2:-/data/local/tmp/kodi_zips}"
D="/storage/emulated/0/Android/data/org.xbmc.kodi/files/.kodi/addons"
BB=/sbin/busybox

[ -d "$SRC" ] || { echo "no such zip dir: $SRC"; exit 1; }
mkdir -p "$D"

ok=0
bad=0
for f in "$SRC"/*.zip; do
  [ -e "$f" ] || continue
  if $BB unzip -o -q "$f" -d "$D"; then
    ok=$((ok+1))
    echo "ok   $(basename "$f")"
  else
    bad=$((bad+1))
    echo "FAIL $(basename "$f")"
  fi
done

chown -R "$UID_KODI":1015 "$D"
$BB chmod -R u+rwX,go+rX "$D"
echo "unzipped $ok, failed $bad, addons now: $($BB ls "$D" | $BB wc -l)"
