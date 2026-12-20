#!/system/bin/sh
# Kembalikan charging ke kondisi normal saat uninstall
CHARGE_CTRL="/sys/class/power_supply/battery/charging_enabled"

if [ -w "$CHARGE_CTRL" ]; then
    echo 1 > "$CHARGE_CTRL" 2>/dev/null
fi

rm -rf /data/adb/msbreewc_fastcharging
echo "msbreewc fastcharging di-uninstall. Charging dikembalikan ke default."
