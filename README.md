# msbreewc_fastcharging
Fast charging booster untuk KernelSU pada Infinix X6882 (MT6789).

## Fitur
- **Batas suhu maksimal 48°C**: Jika suhu baterai mencapai atau melebihi 48°C, charging akan dimatikan secara otomatis untuk melindungi baterai.
- **Resume suhu 45°C**: Jika suhu turun ke 45°C atau di bawahnya, charging dapat dinyalakan kembali (jika baterai belum penuh).
- **Auto cut di 100%**: Charging otomatis mati saat baterai mencapai 100%.
- **Resume di 95%**: Jika baterai turun ke 95% atau di bawahnya setelah cut, charging akan dinyalakan kembali (hanya jika suhu < 45°C).
- **Fast charge boost**: Mencoba mengaktifkan fast charge melalui path sysfs MT6789.

## Instalasi

### Prasyarat
- Ponsel sudah **root** dengan **KernelSU** (bootloader unlock terlebih dahulu).
- Mengetahui path sysfs charging ponsel (cari dengan `ls /sys/class/power_supply/`).

### Langkah-langkah

1. **Buat folder module**:
   ```sh
   mkdir -p /data/adb/modules/msbreewc_fastcharging
   ```

2. **Salin file module** ke dalam folder:
   ```sh
   cp /path/ke/file/module.prop /data/adb/modules/msbreewc_fastcharging/
   cp /path/ke/file/config.sh /data/adb/modules/msbreewc_fastcharging/
   cp /path/ke/file/service.sh /data/adb/modules/msbreewc_fastcharging/
   cp /path/ke/file/post-fs-data.sh /data/adb/modules/msbreewc_fastcharging/
   cp /path/ke/file/uninstall.sh /data/adb/modules/msbreewc_fastcharging/
   ```

3. **Berikan izin eksekusi**:
   ```sh
   chmod +x /data/adb/modules/msbreewc_fastcharging/*.sh
   ```

4. **Edit konfigurasi** (`config.sh`):
   - Cek path di ponsel kamu:
     ```sh
     ls /sys/class/power_supply/
     cat /sys/class/power_supply/battery/uevent
     ```
   - Sesuaikan `CHARGE_CTRL_PATHS` dan `FAST_CHARGE_PATHS` jika path di device kamu berbeda.
   - Batas suhu (`MAX_TEMP=48`, `RESUME_TEMP=45`) sudah diset sesuai permintaan, bisa diubah jika perlu.

5. **Jalankan module** (atau reboot):
   ```sh
   # Jalankan langsung untuk test
   setsid sh /data/adb/modules/msbreewc_fastcharging/service.sh </dev/null >/dev/null 2>&1 &
   
   # Atau jalankan via KernelSU Manager lewat script post-fs-data
   ```

6. **Cek log**:
   ```sh
   cat /data/adb/msbreewc_fastcharging/fastcharge.log
   ```

   Output yang diharapkan saat charging:
   - `Fast charge AKTIF` — fast charge diaktifkan
   - `auto cut charging` — charging mati saat 100%
   - `SUHU TINGGI: xx°C` — charging mati jika suhu >= 48°C

## Kontributor
- Dibuat untuk Infinix X6882 (MT6789) dengan KernelSU

## Lisensi
Open Source — bebas digunakan dan dimodifikasi.
