# Project: Bash Script

Oleh: **Muhammad**

Script monitoring penggunaan disk dengan notifikasi Discord Webhook, dijadwalkan lewat crontab.

## Konfigurasi Awal

Pertama, kita melakukan pengelolaan dan pengecekan status web server Nginx di server Ubuntu:

Memulai layanan Nginx menggunakan perintah berikut:

```bash
sudo systemctl start nginx
```

Hasil:

![Screenshot 1](images/01.png)

Mengatur agar layanan Nginx aktif secara otomatis

```bash
sudo systemctl enable nginx
```

Hasil:

![Screenshot 2](images/02.png)

Memeriksa Status Layanan Nginx, yaitu dengan memastikan layanan berjalan dengan baik active (running).

```bash
sudo systemctl status nginx
```

Hasil:

![Screenshot 3](images/03.png)

## Pengecekan Informasi Sistem

Selanjutnya, kita memeriksa spesifikasi sistem operasi, kapasitas penyimpanan, serta konektivitas jaringan:

Melihat informasi detail mengenai OS Ubuntu, kernel, dan arsitektur menggunakan hostnamectl

```bash
hostnamectl
```

Hasil:

![Screenshot 4](images/04.png)

Memeriksa sisa ruang penyimpanan (filesystem) menggunakan perintah df.

```bash
df -h
```

Hasil:

![Screenshot 5](images/05.png)

Memeriksa versi utilitas curl yang terinstal di sistem.

```bash
curl --version
```

Hasil:

![Screenshot 6](images/06.png)

Melakukan tes koneksi internet ke domain eksternal.

```bash
ping -c 4 google.com
```

Hasil:

![Screenshot 7](images/07.png)

## Pembuatan Script Monitoring Disk

Membuat file script dengan menggunakan teks editor nano untuk membuat file disk_monitor.sh

```bash
nano disk_monitor.sh
```

Hasil:

![Screenshot 8](images/08.png)

Buat script berikut ini  yang berfungsi untuk mengecek apakah penggunaan disk melebihi batas threshold (80%).

```bash
#!/bin/bash
THRESHOLD=80
USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
HOSTNAME=$(hostname)
if [ "$USAGE" -gt "$THRESHOLD" ]; then
    echo "WARNING: Disk usage di $HOSTNAME sudah ${USAGE}%"
else
    echo "AMAN: Disk usage di $HOSTNAME masih ${USAGE}%"
fi
```

Hasil:

![Screenshot 9](images/09.png)

Menjalankan script secara manual untuk memastikan notifikasi berhasil terkirim ke Discord

```bash
bash disk_monitor.sh
```

Hasil:

![Screenshot 10](images/10.png)

## Konfigurasi Discord Webhook

Sebelum menghubungkan script ke Discord, kita perlu mendapatkan URL Webhook:

Masuk ke pengaturan channel #dump, lalu pilih menu Integrations.

![Screenshot 11](images/11.png)

![Screenshot 12](images/12.png)

Buat webhook baru (misalnya dengan nama "Captain Hook"), lalu klik tombol Copy Webhook URL.

![Screenshot 13](images/13.png)

Sekarang kita akan perbarui Script. Masuk ke file disk_monitor.sh

```bash
nano disk_monitor.sh
```

Hasil:

![Screenshot 14](images/14.png)

Masukkan variabel WEBHOOK_URL yang sudah disalin dari Discord beserta perintah curl untuk mengirimkan notifikasi POST berformat JSON jika penggunaan disk melewati batas (threshold)

```bash
#!/bin/bash
WEBHOOK_URL="https://discord.com/api/webhooks/..."
THRESHOLD=17
USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
HOSTNAME=$(hostname)
if [ "$USAGE" -gt "$THRESHOLD" ]; then
    MESSAGE="WARNING: Disk usage di $HOSTNAME sudah ${USAGE}%"
    curl -H "Content-Type: application/json" \
         -X POST \
         -d "{\"content\": \"$MESSAGE\"}" \
         "$WEBHOOK_URL"
else
    echo "AMAN: Disk usage di $HOSTNAME masih ${USAGE}%"
fi
```

Mengubah izin file script agar aman dan dapat dieksekusi.

```bash
chmod 700 disk_monitor.sh
```

Hasil:

![Screenshot 15](images/15.png)

Jalankan kembali script dengan perintah berikut

```bash
./disk_monitor.sh
```

Hasil:

![Screenshot 16](images/16.png)

## Penjadwalan Otomatis dengan Crontab

Agar script berjalan secara otomatis secara berkala, kita menggunakan penjadwal tugas (cron):

Membuka editor crontab untuk user (memilih editor nano nomor 1):

```bash
crontab -e
```

Hasil:

![Screenshot 17](images/17.png)

Menambahkan baris konfigurasi agar script dijalankan secara otomatis setiap 30 menit

```bash
*/30 * * * * /bin/bash /home/uservm1/disk_monitor.sh
```

Hasil:

![Screenshot 18](images/18.png)

Memastikan jadwal cron telah berhasil disimpan dan terdaftar dengan benar:

```bash
crontab -l
```

Hasil:

![Screenshot 19](images/19.png)

Menambahkan output logging agar setiap eksekusi script tercatat ke dalam file log (buka kembali crontab -e dan ubah baris sebelumnya menjadi):

```bash
*/30 * * * * /bin/bash /home/uservm1/disk_monitor.sh >> /home/uservm1/disk_monitor.log 2>&1
```

Memeriksa status layanan background cron untuk memastikan daemon berjalan normal active (running)

```bash
systemctl status cron
```

Hasil:

![Screenshot 20](images/20.png)

Memeriksa isi file log untuk memverifikasi hasil eksekusi script dan proses pengiriman webhook:

```bash
cat /home/uservm1/disk_monitor.log
```

Hasil:

![Screenshot 21](images/21.png)

Validasi hasil notifikasi peringatan (warning) yang masuk secara otomatis sesuai jadwal ke channel Discord #dump

Hasil:

![Screenshot 22](images/22.png)
