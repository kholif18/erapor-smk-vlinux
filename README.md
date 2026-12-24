# e-Rapor SMK 2025.1 — Bundle Linux (Docker)

<p align="center">
  <a href="https://www.docker.com/"><img src="https://img.shields.io/badge/Docker_Compose-V2-2496ED?logo=docker&logoColor=white" alt="Docker Compose V2" /></a>
  <img src="https://img.shields.io/badge/PHP-8.2-777BB4?logo=php&logoColor=white" alt="PHP 8.2" />
  <img src="https://img.shields.io/badge/PostgreSQL-14-4169E1?logo=postgresql&logoColor=white" alt="PostgreSQL 14" />
  <img src="https://img.shields.io/badge/CodeIgniter-4-EF4C34?logo=codeigniter&logoColor=white" alt="CodeIgniter 4" />
  <img src="https://img.shields.io/badge/e--Rapor_SMK-2025.1-blue" alt="Versi 2025.1" />
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License MIT" />
</p>

Port **Linux** dari installer resmi Windows
`Instaler e-Rapor SMK Versi 2025.1.exe` (Inno Setup → CodeIgniter 4 + PHP 8.2 + PostgreSQL).

Aplikasi web asli (source ter-encode **ionCube**) dijalankan **apa adanya** di dalam container,
dengan **PostgreSQL 14** sebagai basis data — **tanpa Wine, tanpa Windows**.
Cukup masuk folder ini → `./run.sh` → buka `http://localhost:3154`.

> 🆕 **Baru mengenal Docker?** Ikuti **[INSTALL.md](INSTALL.md)** — panduan
> langkah-demi-langkah dari nol sampai aplikasi bisa dibuka dan login.

---

## 🚀 Cara Menjalankan

### Prasyarat

- **Docker** + **Docker Compose V2** (`docker compose version`)
- Port **3154** (web) dan **54975** (PostgreSQL) tidak dipakai aplikasi lain

### Langkah

```bash
cd erapor-smk-vlinux
chmod +x run.sh
./run.sh
```

Lalu buka **http://localhost:3154**

> ⏱️ **Import database pertama kali** (dump 13 MB) berjalan otomatis di latar belakang
> dan membutuhkan waktu **10–30 detik**. Bila halaman masih error/kosong, tunggu sebentar lalu muat ulang.

Atau secara manual:

```bash
docker compose up -d --build
# wajib: beri izin tulis ke folder upload/cache/pdf (Apache memakai user www-data)
find writable public -type d -exec chmod 777 {} +
```

### Menghentikan / Mematikan

```bash
docker compose down        # berhenti (data tetap tersimpan di volume)
docker compose down -v     # berhenti + HAPUS database (reset total)
docker compose logs -f     # pantau log
```

---

## 🔑 Login

| Field    | Nilai pertama kali                                |
|----------|---------------------------------------------------|
| Sekolah  | **Belum Ada Sekolah** (sampai data ditarik dari Dapodik) |
| Semester | **2025/2026 Genap** (`20252`)                     |
| Username | `administrator`                                   |
| Password | `administrator`                                   |

> **Penting — kondisi awal sama persis dengan installer Windows.**
> Bundle ini sengaja **tidak** disemai data sekolah contoh. Setelah login pertama,
> lakukan penyiapan awal di aplikasi: **atur webservice Dapodik → tes koneksi →
> ambil semester → ambil semua data**, sesuai Panduan e-Rapor SMK 2025.1
> (juga tersedia di `public/file_panduan/panduan.pdf`).
> Setelah data sekolah masuk, pilihan **Sekolah** pada halaman login akan terisi.
>
> Password default akun yang digenerate administrator (per Panduan):
> guru `@dikdasmen123456*`, siswa `erapor2025*`.
>
> **Ingin mencoba tanpa Dapodik?** Model data dummy tersedia di
> [`docs/seed-contoh.sql`](docs/seed-contoh.sql) — jalankan sekali, lalu
> muncul sekolah contoh **SMK NEGERI 1 CONTOH** dengan akun
> `guru1` / `guru123` (guru mapel Matematika sekaligus wali kelas X RPL 1)
> dan `siswa1` / `siswa123`. Detail di bagian
> [Data Dummy untuk Uji Coba](#-data-dummy-untuk-uji-coba).

---

## 🔌 Menghubungkan Aplikasi Lain ke Database

Database bundle ini boleh dipakai aplikasi pendamping lain (container lain
yang berada di jaringan Docker yang sama, atau aplikasi di host).

### Nilai koneksi

| Variabel | Nilai |
|----------|-------|
| `host` | `erapor-smk-db` bila dari container lain di jaringan `erapor-smk`; `127.0.0.1` bila dari host |
| `port` | `54975` |
| `user` | `postgres` |
| `password` | `rsp_2025dev_rebornrapor25#` |
| `dbname` | `db_neweraporsmk` |

Contoh DSN:

```env
host=erapor-smk-db port=54975 user=postgres password='rsp_2025dev_rebornrapor25#' dbname=db_neweraporsmk
```

> ⚠️ `host=erapor-smk-db` adalah **nama container** PostgreSQL, bukan nama database.
> Nama database ditulis di `dbname=`. Nilai-nilai di atas berasal dari `.env`
> bundle ini (`database.default.*` = `POSTGRES_*`, satu sumber nilai) —
> sama dengan kredensial bawaan installer Windows (`.encapp`).

---

## 🧪 Data Dummy untuk Uji Coba

[`docs/seed-contoh.sql`](docs/seed-contoh.sql) menyemai data minimal agar
seluruh menu per peran muncul tanpa Dapodik: 1 sekolah, 1 PTK guru
(`guru1`/`guru123`, guru Matematika + wali kelas), 2 siswa (`siswa1`/`siswa123`),
kelas **X RPL 1**, 1 pembelajaran, tanggal rapor, setting SKL, dan referensi
kurikulum (10623 Merdeka / 929 & 4 K13 — baris kurikulum ini yang membuat
`list_nilairapor` bisa tampil; tanpa itu endpoint-nya error
`nama_kurikulum on null` karena referensi kurikulum normalnya dari Dapodik).

```bash
docker exec -i erapor-smk-db psql -U postgres -p 54975 \
  -d db_neweraporsmk < docs/seed-contoh.sql
```

Setelah itu login administrator → unggah keempat gambar (**logo pemda, logo
sekolah, tanda tangan kepala sekolah, kop sekolah**) lewat menu logo/TTD —
contoh file 1×1 sudah ada di `public/images/sekolah/40123456_*.png`.
Tanpa itu generate rapor berhenti di pesan *"Logo Pemda; belum lengkap"*.

Data dummy bersifat opsional: untuk kembali ke kondisi fresh installer,
`docker compose down -v && ./run.sh` (tanpa menjalankan seed).

---

## ✅ Fitur yang Sudah Diuji

Diuji pada **2026-12-24** di PC ini (Docker Compose V2), mode `CI_ENVIRONMENT = production`.
**Seluruh halaman dicek minimum 2×** (crawl menu per peran + uji fungsional;
hasil antar-pass dibandingkan dan identik):

| # | Fitur | Status |
|---|-------|--------|
| 1 | Halaman login tampil (HTTP 200, tema `smk-theme`, footer "Versi 2025.1") | ✅ |
| 2 | Dropdown **Sekolah & Semester** terisi dari database (fresh: "Belum Ada Sekolah" + `20252`; dengan dummy: SMK NEGERI 1 CONTOH) | ✅ |
| 3 | **Login 3 peran** — administrator, guru (`guru1`), siswa (`siswa1`) → "Login Sukses", dashboard masing-masing (`/dashboard/admin|guru|siswa`) | ✅ |
| 4 | **Sweep menu Admin: 65 halaman HTTP 200** (3 pass identik) — termasuk `backup_restore`, `koneksi`, cetak UKK/skillpass/SKL/transkrip, leger, PKL, kokurikuler | ✅ |
| 5 | **Sweep menu Guru: 28 halaman HTTP 200** (2 pass identik; 18 menu wali kelas muncul setelah dummy kurikulum+kelas terisi — *input_absensi*, *catatan wali*, *kenaikan*, *data_siswa_walas*, dst.) | ✅ |
| 6 | **Sweep menu Siswa: 5 halaman HTTP 200** (2 pass identik) | ✅ |
| 7 | `list_nilairapor` (POST, rombel dummy) → tabel siswa tampil | ✅ |
| 8 | **Generate rapor per siswa** (`generate_rapor_merdeka25`) → "Proses Cetak Nilai Rapor Selesai" + PDF per siswa valid | ✅ |
| 9 | **Generate rapor per kelas** (`buat_rapor_merdeka25`) → PDF `Rapor XRPL1.pdf`, terunduh via HTTP 200 `application/pdf` | ✅ |
| 10 | Unduh PDF panduan (`/file_panduan/panduan.pdf`, range 206) & aset statis | ✅ |
| 11 | **Upload logo/ttd/kop** (`upload_logottd`) → file tersimpan + baris `tambah.logo_ttdkepsek` terisi | ✅ |
| 12 | **Backup aplikasi** (`backup_apperapor`) → berkas `.xsp` tercipta di `public/bcfile/` | ✅ |
| 13 | `tes_koneksi` Dapodik tanpa webservice → JSON error rapi ("Data Webservice tidak ditemukan"), bukan 500 | ✅ |
| 14 | Password salah ditolak ("Maaf Password anda salah"); **logout** menutup sesi; halaman terproteksi kembali ke login | ✅ |
| 15 | Hak akses peran: guru/siswa ke halaman admin (dan admin ke halaman guru/siswa) → `/aksesdibatasi` | ✅ |
| 16 | Siklus `docker compose down && up -d` — data dummy **bertahan**, login tetap bisa | ✅ |
| 17 | ionCube Loader aktif di PHP 8.2; ekstensi pgsql/gd/zip/bz2/intl/exif/gettext/bcmath terpasang | ✅ |

Interaksi tarik/kirim **Dapodik sungguhan** dan unduh rapor oleh siswa
(menunggu izin tampil dari admin/wali kelas) belum bisa diuji di PC ini
karena tidak ada server Dapodik — perilaku keduanya mengikuti aplikasi aslinya.

---

## ⚠️ Kecacatan Bawaan Aplikasi

> **Bukan bug port Linux.** Source `app/` terverifikasi **identik byte-to-byte**
> dengan ekstraksi installer Windows. Kecacatan di bawah adalah logika aplikasi
> aslinya (terdiagnosis dari log: `Undefined variable $proff`), dan akan sama
> perilakunya di Windows.

| Halaman / route | Gejala | Sebab |
|---|---|---|
| `/pengembangan` tanpa login, atau login sebagai **siswa** | HTTP 500 `Undefined variable $proff` | Halaman crash/pengembangan memakai variabel profil yang tidak disiapkan untuk sesi kosong/peran siswa. Setelah login **admin/guru**: normal (200) |
| `/aplikasi_crash` tanpa login / sebagai siswa | HTTP 500 `Undefined variable $proff` | Halaman crash app itu sendiri gagal dirender tanpa sesi admin/guru — rantai inilah yang terlihat saat membuka halaman terproteksi tanpa login (302 → `/aplikasi_crash` → 500) |
| `/aksesdibatasi` tanpa login | 302 → `/aplikasi_crash` → 500 (efek di atas) | Sama seperti di atas; setelah login peran apa pun normal (200) |

---

## 🏗️ Arsitektur & Stack

```
┌──────────────────────────────────────────────────────────┐
│  Browser → http://localhost:3154                         │
└───────────────────────────┬──────────────────────────────┘
                            │
        ┌───────────────────┴─────────────────────┐
        │  erapor-smk-web  (php:8.2-apache)       │  ← network_mode: service:db
        │  • Apache :3154  • ionCube Loader       │
        │  • ekstensi: pdo_pgsql, gd, zip, bz2,   │
        │    intl, exif, gettext, bcmath, curl…   │
        └───────────────────┬─────────────────────┘
                            │  localhost:54975 (satu stack jaringan)
        ┌───────────────────┴─────────────────────┐
        │  erapor-smk-db  (postgres:14-alpine)    │
        │  • db: db_neweraporsmk                  │
        │  • volume: pgdata (bertahan saat restart)│
        │  • impor otomatis db-init/*.sql         │
        └─────────────────────────────────────────┘
```

| Komponen | Versi / Teknologi |
|----------|-------------------|
| Runtime web | PHP **8.2** + Apache (image resmi `php:8.2-apache`) |
| Framework | CodeIgniter **4** (source **ionCube-encoded**) |
| Basis data | PostgreSQL **14** (dump asli dari DB 14.17) |
| Dekoder | ionCube Loader untuk PHP 8.2 (Linux x86-64) |
| Orkestrasi | Docker Compose **V2** |
| Batas PHP | upload/post 512M, memori 1G, `max_execution_time` 300, `max_input_vars` 50000, zona `Asia/Jakarta` |

Port container **3154** (web) dan **54975** (DB) adalah port default bawaan
installer SMK (`.encapp` / `configapp/config.php`), bukan karangan bundle ini.

---

## 📁 Struktur Repository

| Path | Fungsi |
|------|--------|
| `app/` | Aplikasi CodeIgniter 4 (source **ionCube-encoded**, tidak bisa diedit) |
| `public/` | Document root — aset, gambar, PDF hasil generate, panduan |
| `writable/` | Cache, log, sesi CodeIgniter |
| `db-init/` | Dump PostgreSQL asli installer (`dberaporkemd2025.sql`) — diimpor otomatis saat pertama `up` |
| `docs/seed-contoh.sql` | Data dummy opsional (sekolah/guru/siswa/kelas) agar semua menu muncul tanpa Dapodik |
| `vendor/` | Dependensi Composer (sudah dibundel, tanpa perlu `composer install`) |
| `Dockerfile` | PHP 8.2 + Apache + ionCube + ekstensi + pengaturan php.ini |
| `docker-compose.yml` | Service `db` (PostgreSQL 14) + `web` (berbagi jaringan dengan `db`) |
| `run.sh` | Script satu perintah: build → start → fix permission |
| `.env` | Konfigurasi CodeIgniter + kredensial `POSTGRES_*` (satu sumber nilai) |

### Bagaimana installer Windows dibongkar

1. `Instaler e-Rapor SMK Versi 2025.1.exe` adalah **Inno Setup 6.1** — diekstrak
   dengan `innoextract` (tanpa menjalankannya sama sekali).
2. Folder aplikasi di dalamnya (`app/wwwroot/`) menjadi akar bundle ini;
   `app/` terverifikasi **identik byte-to-byte** dengan hasil ekstraksi.
3. Dump database diambil dari `app/temp/dberaporkemd2025.sql`
   (bukti asal: skrip installer `configapp/setdbtabel.ini` menjalankan
   `createdb db_neweraporsmk` lalu `psql -d db_neweraporsmk -f …sql`).
4. Versi runtime dibaca dari artefak installer: PHP **8.2.28**
   (`app/php/snapshot.txt`, `ioncube_loader_win_8.2.dll`) dan
   PostgreSQL **14.17** (`app/pgsql/bin/postgres.exe`) — karenanya
   container memakai PHP 8.2 + PostgreSQL 14.
5. Ekstensi PHP mengikuti `app/configapp/php.ini` installer
   (bz2, curl, fileinfo, gd, gettext, intl, mbstring, exif, openssl,
   pdo_pgsql, pgsql, zip + bcmath bawaan).

---

## 🛠️ Pemecahan Masalah

| Gejala | Penyebab | Solusi |
|--------|----------|--------|
| Upload gagal: `Could not move file ... Reason:` | Folder tujuan tak bisa ditulis Apache | `find writable public -type d -exec chmod 777 {} +` (atau jalankan ulang `./run.sh`) |
| Halaman kosong / error `Cache unable to write` | `writable/` tak bisa ditulis | `chmod -R 777 writable` |
| Halaman masih kosong / HTTP 500 saat baru `up` | Impor DB belum selesai | Tunggu 10–30 detik, muat ulang |
| Port sudah dipakai | Bentrok dengan aplikasi lain | Ubah `3154:3154` / `54975:54975` di `docker-compose.yml` (dan `database.default.port` + perintah `postgres -p …` bila port DB diubah) |
| Ingin lihat detail error PHP | Mode production menyembunyikan error | Di `.env` ubah `CI_ENVIRONMENT = development`, lalu `docker compose restart web` |
| Database kacau / ingin mulai bersih | — | `docker compose down -v && ./run.sh` |
| Error 500 setelah clone baru | Izin file belum diperbaiki | Jalankan `./run.sh` (langkah `[2/3]` otomatis memperbaiki permission) |

---

## 📜 Catatan Teknis

- **ionCube Loader** (PHP 8.2) terpasang di container; source asli **tidak dapat dimodifikasi**,
  sehingga semua penyesuaian dilakukan di **level environment** (Docker / PHP / DB / permission).
- Batas PHP di `Dockerfile` adalah penyesuaian wajar dari `php.ini` installer Windows
  (upload 50G, post 4G, memori tanpa batas, waktu eksekusi tanpa batas di sana);
  `max_input_vars = 50000` dan `default_socket_timeout = 600` dipertahankan persis.
- `docker-compose.yml` memakai `network_mode: "service:db"` agar aplikasi dapat menghubungi
  PostgreSQL lewat `localhost:54975` — persis seperti konfigurasi installer Windows-nya.
- Kredensial database di bawah ini **hanya untuk bundle lokal / pengembangan** —
  jangan dipakai di produksi publik. Ganti di `.env` (`database.default.password`
  **dan** `POSTGRES_PASSWORD`) sebelum dipakai sungguhan.

  | Item     | Nilai |
  |----------|-------|
  | Host     | `127.0.0.1` port `54975` (hanya di jaringan container) |
  | Database | `db_neweraporsmk` |
  | User     | `postgres` |
  | Password | `rsp_2025dev_rebornrapor25#` |

- Log kontainer: `docker compose logs -f web` · Log aplikasi: `writable/logs/`.

---

## 📄 Lisensi & Atribusi

- **Aplikasi e-Rapor SMK 2025.1** — Direktorat SMK, Kementerian Pendidikan,
  Kebudayaan, Riset, dan Teknologi Republik Indonesia. Dikembangkan oleh
  I Nyoman Pasek, S.Pd., M.Pd. Seluruh hak cipta tetap milik penerbit resmi.
- **Kode pendukung** (CodeIgniter 4, komponen MIT) mengikuti lisensi [MIT](LICENSE).

Repository ini **hanya bundel runtime Linux/Docker** untuk memudahkan pemasangan
aplikasi resmi tersebut di sistem Linux; tidak mengubah perilaku aplikasi.
