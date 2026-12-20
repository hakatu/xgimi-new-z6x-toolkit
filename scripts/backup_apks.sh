#!/usr/bin/env bash
# Back up every installed APK plus the system package database to a local folder.
# Needs root on the device (busybox tar). Usage: scripts/backup_apks.sh [outdir]
set -euo pipefail

ADB="${ADB:-adb}"
OUT="${1:-backup}"
mkdir -p "$OUT"

echo "== package list =="
"$ADB" shell pm list packages -f | tr -d '\r' | sed -e 's/^package://' -e 's/=.*$//' \
  > "$OUT/apk_paths.txt"
echo "$(wc -l < "$OUT/apk_paths.txt" | tr -d ' ') apk paths"

"$ADB" push "$OUT/apk_paths.txt" /data/local/tmp/apk_paths.txt >/dev/null

echo "== tar =="
"$ADB" shell su -c '/sbin/busybox tar -cf /data/local/tmp/apks.tar -T /data/local/tmp/apk_paths.txt'
"$ADB" pull /data/local/tmp/apks.tar "$OUT/apks.tar"
entries=$("$ADB" shell su -c '/sbin/busybox tar -tf /data/local/tmp/apks.tar | wc -l' | tr -d '\r')
echo "tar entries: $entries"

echo "== system package database =="
for f in packages.xml packages-backup.xml packages.list runtime-permissions.xml; do
  "$ADB" shell su -c "cp /data/system/$f /data/local/tmp/$f 2>/dev/null" || true
  "$ADB" pull "/data/local/tmp/$f" "$OUT/$f" >/dev/null 2>&1 || true
done

echo "== settings dumps =="
"$ADB" shell settings list global  > "$OUT/settings_global.txt"
"$ADB" shell settings list secure  > "$OUT/settings_secure.txt"
"$ADB" shell settings list system  > "$OUT/settings_system.txt"
"$ADB" shell getprop               > "$OUT/props.txt"

ls -l "$OUT"
