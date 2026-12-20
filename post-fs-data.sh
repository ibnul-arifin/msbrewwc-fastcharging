#!/system/bin/sh
# Mulai service msbreewc fastcharging setelah boot
setsid sh /data/adb/modules/msbreewc_fastcharging/service.sh </dev/null >/dev/null 2>&1 &
