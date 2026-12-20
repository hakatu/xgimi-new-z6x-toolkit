#!/system/bin/sh
# restore all debloated packages (run as shell via adb)
export PATH=/system/bin:/system/xbin:/sbin
while read p; do
  [ -z "$p" ] && continue
  pm enable --user 0 $p
done < /data/local/tmp/debloat_list.txt