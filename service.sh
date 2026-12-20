#!/system/bin/sh
# msbreewc fastcharging service untuk KernelSU (Infinix X6882 / MT6789)

. "$(dirname "$0")/config.sh"

LOG="/data/adb/msbreewc_fastcharging/fastcharge.log"

log() {
    mkdir -p "$(dirname "$LOG")" 2>/dev/null
    echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG" 2>/dev/null
}

read_val() {
    [ -r "$1" ] || { echo ""; return 1; }
    cat "$1" 2>/dev/null | tr -d '[:space:]'
}

write_val() {
    [ -w "$1" ] || return 1
    printf '%s' "$2" > "$1" 2>/dev/null
}

# Cari path charging_enabled yang writable
CHARGE_CTRL=""
for p in $CHARGE_CTRL_PATHS; do
    if [ -w "$p" ]; then
        CHARGE_CTRL="$p"
        log "Charging control: $p"
        break
    fi
done

# Cari path fast_charging yang writable
FAST_CTRL=""
for p in $FAST_CHARGE_PATHS; do
    if [ -w "$p" ]; then
        FAST_CTRL="$p"
        log "Fast charge control: $p"
        break
    fi
done

[ -z "$CHARGE_CTRL" ] && log "PERINGATAN: tidak ada path charging_enabled yang writable!"
[ -z "$FAST_CTRL" ] && log "INFO: tidak ada path fast_charging writable (fast charge boost dilewati)"

get_capacity() {
    local c
    c=$(read_val "$CAPACITY_PATH")
    case "$c" in
        ''|*[!0-9]*)
            c=$(grep 'POWER_SUPPLY_CAPACITY=' "$BAT_PATH/uevent" 2>/dev/null | cut -d= -f2 | tr -d '[:space:]')
            ;;
    esac
    echo "$c"
}

get_temp_c() {
    local raw
    raw=$(read_val "$TEMP_PATH")
    case "$raw" in
        ''|*[!0-9]*)
            raw=$(grep 'POWER_SUPPLY_TEMP=' "$BAT_PATH/uevent" 2>/dev/null | cut -d= -f2 | tr -d '[:space:]')
            ;;
    esac
    case "$raw" in
        ''|*[!0-9]*) echo "0"; return 1;;
    esac
    # Beda kernel: beberapa dalam decicelsius (340 = 34°C), beberapa langsung Celsius
    if [ "$raw" -gt 100 ]; then
        echo $((raw / 10))
    else
        echo "$raw"
    fi
}

stop_charging() {
    [ -n "$CHARGE_CTRL" ] || return 0
    write_val "$CHARGE_CTRL" 0 && log "Charging DIMATIKAN"
}

start_charging() {
    [ -n "$CHARGE_CTRL" ] || return 0
    write_val "$CHARGE_CTRL" 1 && log "Charging DINYALAKAN"
    [ -n "$FAST_CTRL" ] && write_val "$FAST_CTRL" 1 && log "Fast charge AKTIF"
}

enable_fast_charge() {
    [ "$FAST_CHARGE_ENABLE" = "1" ] || return 0
    [ -n "$FAST_CTRL" ] || return 0
    write_val "$FAST_CTRL" 1
}

is_charging() {
    local st
    st=$(read_val "$STATUS_PATH")
    case "$st" in
        Charging|charging) return 0;;
        *) return 1;;
    esac
}

# ==================== MAIN LOOP ====================

log "=== msbreewc fastcharging started (Infinix X6882 / MT6789) ==="
log "MAX_TEMP=$MAX_TEMP°C | RESUME_TEMP=$RESUME_TEMP°C | CUT=$CUT_LEVEL% | RESUME=$RESUME_LEVEL% | POLL=${POLL_INTERVAL}s"

CHARGING_ON=1   # 1 = charging diizinkan, 0 = terpaksa mati

while true; do
    cap=$(get_capacity)
    temp=$(get_temp_c)

    case "$cap" in ''|*[!0-9]*) cap=0;; esac
    case "$temp" in ''|*[!0-9]*) temp=0;; esac

    # --- Proteksi suhu ---
    if [ "$CHARGING_ON" = "1" ] && [ "$temp" -ge "$MAX_TEMP" ]; then
        log "SUHU TINGGI: ${temp}°C (>= ${MAX_TEMP}°C) -> mematikan charging"
        stop_charging
        CHARGING_ON=0
    elif [ "$CHARGING_ON" = "0" ] && [ "$temp" -le "$RESUME_TEMP" ]; then
        if [ "$cap" -le "$RESUME_LEVEL" ]; then
            log "Suhu turun ke ${temp}°C (<= ${RESUME_TEMP}°C) dan baterai ${cap}% -> nyalakan charging"
            start_charging
            CHARGING_ON=1
        fi
    fi

    # --- Proteksi kapasitas ---
    if [ "$CHARGING_ON" = "1" ] && [ "$cap" -ge "$CUT_LEVEL" ]; then
        log "Baterai ${cap}% (>= ${CUT_LEVEL}%) -> auto cut charging"
        stop_charging
        CHARGING_ON=0
    elif [ "$CHARGING_ON" = "0" ] && [ "$cap" -le "$RESUME_LEVEL" ]; then
        if [ "$temp" -le "$RESUME_TEMP" ]; then
            log "Baterai turun ke ${cap}% (<= ${RESUME_LEVEL}%) -> nyalakan charging kembali"
            start_charging
            CHARGING_ON=1
        fi
    fi

    # Pastikan fast charge aktif saat charging dan diizinkan
    if [ "$CHARGING_ON" = "1" ] && is_charging; then
        enable_fast_charge
    fi

    sleep "$POLL_INTERVAL"
done