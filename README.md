# Pengembangan Sistem Pengolahan dan Pemantauan Data Kurs Mata Uang

Mini project untuk mengambil, membersihkan, menyimpan, mengolah, mencadangkan, dan menampilkan data kurs mata uang secara otomatis. Data diperoleh dari **Frankfurter API**, diproses menggunakan Bash dan Python, lalu ditampilkan melalui dashboard web yang dijalankan dengan Apache.

Proyek ini mengintegrasikan tiga bidang pekerjaan:

- **Data Engineering:** pengambilan data API, validasi, data cleaning, penyimpanan CSV, snapshot, dan statistik.
- **System Administration:** pengelolaan Linux, Cron Job, pipeline, Apache, backup, dan archiving.
- **DevOps:** pengelolaan kode menggunakan Git/GitHub serta otomasi lokal menggunakan Git Hook.

---

## 1. Fitur Utama

1. Mengambil data kurs dari lima pasangan mata uang melalui Frankfurter API.
2. Menggabungkan respons API ke dalam file JSON dan CSV.
3. Memvalidasi serta membersihkan data yang tidak sesuai.
4. Menyimpan data mentah dan data bersih berdasarkan tanggal.
5. Menyimpan riwayat perubahan kurs ke `riwayat_kurs.csv`.
6. Menghitung statistik dasar: jumlah data valid, rata-rata, nilai minimum, dan maksimum.
7. Menjalankan proses utama secara berkala menggunakan Cron Job.
8. Menampilkan informasi kurs melalui dashboard web berbasis Apache.
9. Membuat backup lokal dan arsip data berformat `.tar.gz`.
10. Menyediakan simulasi remote backup menggunakan SSH dan Rsync.
11. Mengelola versi kode menggunakan Git dan GitHub.

## 2. Sumber Data

Data diambil dari **Frankfurter API** menggunakan endpoint berikut:

| Pasangan Mata Uang | Endpoint |
|---|---|
| USD/JPY | `https://api.frankfurter.dev/v2/rate/USD/JPY` |
| EUR/IDR | `https://api.frankfurter.dev/v2/rate/EUR/IDR` |
| USD/IDR | `https://api.frankfurter.dev/v2/rate/USD/IDR` |
| JPY/IDR | `https://api.frankfurter.dev/v2/rate/JPY/IDR` |
| MYR/IDR | `https://api.frankfurter.dev/v2/rate/MYR/IDR` |

Field utama yang digunakan adalah `date`, `base`, `quote`, dan `rate`.

## 3. Teknologi dan Dependency

### Sistem dan aplikasi

| Dependency | Kegunaan |
|---|---|
| Debian Linux | Sistem operasi/server untuk menjalankan proyek |
| Bash | Menjalankan script dan mengatur alur pipeline |
| `curl` | Mengambil data dari Frankfurter API |
| `jq` | Memvalidasi, mengolah, dan mengubah JSON menjadi CSV |
| Python 3 | Menyimpan snapshot riwayat kurs |
| `awk` | Menghitung statistik dasar dari CSV |
| `find` | Menemukan direktori dan file berdasarkan tanggal |
| `tar` | Membuat arsip data `.tar.gz` |
| `rsync` | Backup dan sinkronisasi file |
| Cron | Menjalankan pipeline secara terjadwal |
| Apache2 | Menyajikan dashboard melalui web server |
| Git dan GitHub | Mengelola versi dan menyimpan kode proyek |
| OpenSSH Server | Koneksi SSH untuk simulasi remote backup |

Script Python menggunakan **standard library** (`csv`, `pathlib`, dan `datetime`), sehingga tidak memerlukan instalasi paket Python tambahan melalui `pip`.

Dashboard menggunakan HTML, CSS, dan JavaScript. Grafik pada dashboard menggunakan Chart.js apabila pustaka tersebut dipanggil oleh file dashboard.

### Instalasi dependency di Debian

```bash
sudo apt update
sudo apt install -y curl jq python3 gawk findutils tar rsync cron apache2 git openssh-server
```

Aktifkan layanan yang digunakan:

```bash
sudo systemctl enable --now cron
sudo systemctl enable --now apache2
```

`openssh-server` diperlukan jika ingin melakukan pengujian backup melalui SSH. Jika hanya menjalankan pengambilan dan pengolahan data, layanan SSH bersifat opsional.

Periksa versi aplikasi:

```bash
curl --version
jq --version
python3 --version
git --version
rsync --version
```

## 4. Struktur Direktori

Struktur utama proyek:

```text
mini-project/
├── data/
│   ├── raw/
│   │   └── YYYY-MM-DD/
│   │       └── gabungan.json
│   └── clean/
│       ├── YYYY-MM-DD/
│       │   ├── gabungan.csv
│       │   └── statistik.txt
│       └── gabungan.csv
├── scripts/
│   ├── update_data.sh
│   ├── clean_data.sh
│   ├── save_snapshot.py
│   ├── statistik.sh
│   ├── run_pipeline.sh
│   ├── publish_dashboard.sh
│   ├── backup_data.sh
│   └── archive_data.sh
├── web/
│   └── index.html
├── logs/
│   ├── update.log
│   ├── clean.log
│   ├── statistik.log
│   ├── backup.log
│   ├── archive.log
│   ├── pipeline.log
│   ├── access.log
│   └── pipeline_status.txt
├── archive/
├── backup/
├── gabungan.json
├── gabungan.csv
└── riwayat_kurs.csv
```

Keterangan:

- `data/raw/` menyimpan salinan data mentah berdasarkan tanggal.
- `data/clean/` menyimpan hasil data cleaning.
- `scripts/` berisi seluruh script otomatisasi.
- `web/` berisi file dashboard.
- `logs/` menyimpan catatan proses dan status pipeline.
- `archive/` menyimpan arsip data lama.
- `backup/` menyimpan salinan data dan arsip.
- `riwayat_kurs.csv` menyimpan catatan snapshot kurs dari setiap proses yang dijalankan.

## 5. Alur Kerja Sistem

Pipeline utama dijalankan melalui `scripts/run_pipeline.sh` dengan urutan:

```text
Frankfurter API
      |
      v
update_data.sh
      |
      v
clean_data.sh
      |
      v
save_snapshot.py
      |
      v
statistik.sh
      |
      v
publish_dashboard.sh
      |
      v
Dashboard Apache
```

### Penjelasan proses

1. **Pengambilan data** — `update_data.sh` mengambil lima respons API, memvalidasi struktur JSON, menggabungkan data, lalu menghasilkan `gabungan.json` dan `gabungan.csv`.
2. **Data cleaning** — `clean_data.sh` memeriksa format tanggal, kode mata uang, dan nilai kurs. Data duplikat dihapus, kemudian data mentah dan hasil bersih disimpan berdasarkan tanggal.
3. **Penyimpanan snapshot** — `save_snapshot.py` menambahkan data bersih ke `riwayat_kurs.csv` dengan timestamp.
4. **Pengolahan statistik** — `statistik.sh` menghitung jumlah data valid, rata-rata, nilai kurs terendah, dan tertinggi.
5. **Pembaruan dashboard** — `publish_dashboard.sh` menyalin data CSV, statistik, riwayat kurs, dan status pipeline ke direktori web Apache.

> Catatan: script backup dan archiving tersedia sebagai proses terpisah. Keduanya tidak dipanggil oleh `run_pipeline.sh` pada susunan script yang didokumentasikan di sini.

## 6. Cara Menjalankan Proyek

### A. Siapkan direktori dan script

Clone repository:

```bash
git clone <URL_REPOSITORY_GITHUB>
cd mini-project
```

Berikan izin eksekusi:

```bash
chmod +x scripts/*.sh
```

**Penting:** sesuaikan variabel `PROJECT_DIR` di `scripts/run_pipeline.sh` dengan lokasi hasil clone pada komputer masing-masing. Sesuaikan juga `WEB_DIR` jika direktori Apache berbeda. Script pipeline yang digunakan dalam proyek ini memiliki lokasi direktori yang ditulis secara eksplisit.

### B. Siapkan direktori dashboard Apache

Pastikan direktori tujuan tersedia:

```bash
sudo mkdir -p /var/www/webhtml
```

Konfigurasikan Apache agar DocumentRoot mengarah ke `/var/www/webhtml`, kemudian pastikan akun yang menjalankan pipeline memiliki izin untuk menyalin file ke direktori tersebut.

Aktifkan Apache:

```bash
sudo systemctl enable --now apache2
sudo systemctl status apache2
```

### C. Jalankan pipeline secara manual

Dari direktori proyek:

```bash
/bin/bash scripts/run_pipeline.sh
```

Periksa log:

```bash
tail -n 30 logs/pipeline.log
```

Periksa status:

```bash
cat logs/pipeline_status.txt
```

Status yang digunakan:

- `RUNNING` — pipeline sedang berjalan.
- `SUCCESS` — seluruh tahapan pipeline berhasil.
- `FAILED` — salah satu tahapan pipeline gagal.

### D. Atur Cron Job

Buka konfigurasi Cron:

```bash
crontab -e
```

Contoh jadwal setiap satu jam:

```cron
0 * * * * /bin/bash /LOKASI/mini-project/scripts/run_pipeline.sh
```

Ganti `/LOKASI/mini-project` dengan lokasi direktori proyek yang sebenarnya.

Periksa jadwal:

```bash
crontab -l
```

Periksa layanan Cron:

```bash
sudo systemctl status cron
```

## 7. Backup dan Archiving

### Backup lokal

Jalankan:

```bash
/bin/bash scripts/backup_data.sh
```

Script ini menggunakan Rsync untuk menyalin direktori `data/` dan `archive/` ke dalam direktori `backup/`.

### Archiving

Jalankan:

```bash
/bin/bash scripts/archive_data.sh
```

Script mengarsipkan folder data bertanggal lebih lama dari tanggal saat ini ke dalam file `.tar.gz` di direktori `archive/`.

Contoh nama arsip:

```text
archive/
└── data_YYYY-MM-DD.tar.gz
```

### Simulasi remote backup dengan SSH dan Rsync

Remote backup dapat diuji dengan mengirim direktori proyek ke akun pengguna lain atau mesin Linux tujuan.

Contoh simulasi pada mesin yang sama:

```bash
rsync -av --exclude='.git' /LOKASI/mini-project/ userbackup@localhost:/home/userbackup/backup-remote/
```

Untuk backup ke mesin berbeda, ganti `localhost` dengan alamat IP atau hostname mesin tujuan dan pastikan SSH sudah dikonfigurasi.

**Batasan pengujian:** penggunaan `localhost` hanya menyimulasikan transfer antar-akun dalam satu mesin. Pengujian tersebut belum membuktikan transfer antarserver atau antarperangkat.

## 8. Git, GitHub, dan Git Hook

Git digunakan untuk mencatat perubahan kode, sedangkan GitHub digunakan sebagai tempat penyimpanan repository dan kolaborasi tim.

Perintah dasar:

```bash
git status
git add .
git commit -m "Deskripsi perubahan"
git push origin main
```

Proyek juga menggunakan Git Branch untuk memisahkan pengembangan fitur sebelum digabungkan ke branch utama.

Git Hook `post-merge` dapat digunakan untuk menjalankan pipeline setelah proses merge lokal. Perlu diperhatikan bahwa file di `.git/hooks/` bersifat lokal dan **tidak ikut tersimpan atau terkirim melalui push Git biasa**. Hook perlu dipasang secara terpisah pada setiap clone yang membutuhkannya.

## 9. Monitoring dan Log

| File log | Informasi |
|---|---|
| `logs/update.log` | Aktivitas pengambilan data API |
| `logs/clean.log` | Aktivitas data cleaning |
| `logs/statistik.log` | Proses perhitungan statistik |
| `logs/pipeline.log` | Urutan dan hasil proses pipeline |
| `logs/backup.log` | Aktivitas backup lokal |
| `logs/archive.log` | Aktivitas archiving |
| `logs/pipeline_status.txt` | Status terakhir pipeline |

Contoh melihat log pipeline secara langsung:

```bash
tail -f logs/pipeline.log
```

## 10. Catatan Penggunaan

- Pastikan mesin memiliki koneksi internet agar dapat mengakses Frankfurter API.
- Pastikan `curl` dan `jq` telah terpasang sebelum menjalankan script pengambilan data.
- Pastikan path proyek di `run_pipeline.sh` sesuai dengan lokasi instalasi.
- Pastikan direktori tujuan Apache dapat ditulis oleh akun yang menjalankan pipeline.
- Cron Job berjalan menggunakan environment yang lebih terbatas daripada terminal interaktif. Gunakan path absolut pada konfigurasi Cron.
- File data hasil proses, log, backup, dan arsip dapat terus bertambah. Atur kebijakan penyimpanan sesuai kebutuhan.
- Jangan menyimpan password, private SSH key, atau kredensial pribadi ke repository publik.

## 11. Pengembang

Mini project ini dikerjakan secara berkelompok dengan pembagian pekerjaan yang mencakup:

- Data Engineering
- System Administration
- DevOps

**Judul proyek:** Pengembangan Sistem Pengolahan dan Pemantauan Data Kurs Mata Uang.
