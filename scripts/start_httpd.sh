#!/system/bin/sh
# Start the local IPTV playlist server (TiviMate playlist source)
for i in 1 2 3 4 5 6 7 8 9 10; do
  [ -d /sdcard/iptv ] && break
  sleep 3
done
if ! /sbin/busybox netstat -ltn 2>/dev/null | /sbin/busybox grep -q ':8088 '; then
  /sbin/busybox httpd -p 8088 -h /sdcard/iptv
fi
