#!/system/bin/sh
# msbreewc fastcharging — konfigurasi (sesuaikan jika perlu)

# Path baterai (sesuai output uevent kamu: battery)
BAT_PATH="/sys/class/power_supply/battery"

CAPACITY_PATH="$BAT_PATH/capacity"
STATUS_PATH="$BAT_PATH/status"
TEMP_PATH="$BAT_PATH/temp"

# Path kontrol charging — dicoba satu per satu sampai ketemu yang writable
CHARGE_CTRL_PATHS="
  /sys/class/power_supply/battery/charging_enabled
  /sys/class/power_supply/charger/charging_enabled
  /sys/class/power_supply/mtk-master-charger/charging_enabled
  /sys/class/power_supply/mtk-slave-charger/charging_enabled
"

# Path fast charge boost — dicoba satu per satu
FAST_CHARGE_PATHS="
  /sys/class/power_supply/battery/fast_charging
  /sys/class/power_supply/charger/fast_charging
  /sys/class/power_supply/mtk-master-charger/fast_charging
"

# Batas suhu maksimal (Celsius)
MAX_TEMP=48

# Kembalikan charging jika suhu turun ke (Celsius)
RESUME_TEMP=45

# Cut charging saat mencapai persentase ini
CUT_LEVEL=100

# Nyalakan charging kembali jika turun ke persentase ini (5% di bawah 100)
RESUME_LEVEL=95

# Interval cek (detik)
POLL_INTERVAL=5

# Aktifkan fast charge boost (1 = aktif)
FAST_CHARGE_ENABLE=1
