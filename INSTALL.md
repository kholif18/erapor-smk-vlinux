# 📦 Panduan Pemasangan (INSTALL)

Panduan langkah-demi-langkah untuk **orang awam** — dari nol sampai e-Rapor SMK
2025.1 jalan di komputer Anda. Tidak perlu tahu pemrograman; cukup ikuti urutannya.

> **Ringkasan 4 langkah:**
> 1. Pasang Docker → 2. Siapkan folder aplikasi → 3. Jalankan `./run.sh` → 4. Buka `http://localhost:3154`

---

## Daftar Isi

- [1. Apa yang Anda Butuhkan](#1-apa-yang-anda-butuhkan)
- [2. Pasang Docker (Windows / macOS / Linux)](#2-pasang-docker-windows--macos--linux)
- [3. Siapkan Aplikasi](#3-siapkan-aplikasi)
- [4. Jalankan Aplikasi (Pertama Kali)](#4-jalankan-aplikasi-pertama-kali)
- [5. Cek Berhasil atau Tidak](#5-cek-berhasil-atau-tidak)
- [6. Berhentikan & Menjalankan Lagi](#6-berhentikan--menjalankan-lagi)
- [7. Setelah Login Pertama: Tarik Data Dapodik](#7-setelah-login-pertama-tarik-data-dapodik)
- [8. Masalah Umum](#8-masalah-umum)
- [9. Menghapus / Reset Total](#9-menghapus--reset-total)
- [10. Pertanyaan yang Sering Ditanyakan](#10-pertanyaan-yang-sering-ditanyakan)

---

## 1. Apa yang Anda Butuhkan

| Kebutuhan | Keterangan |
|-----------|-----------|
| Komputer / server | Windows 10/11, macOS, atau Linux (Ubuntu/Debian/Alma/Rocky/Fedora) |
| RAM | Minimal **2 GB** (disarankan 4 GB) |
| Disk kosong | Minimal **5 GB** |
| Internet | Hanya saat **unduh gambar Docker pertama kali** — setelah itu bisa offline |
| Akun admin | Windows/macOS: dibutuhkan saat memasang Docker |

> Tidak perlu memasang PHP, Apache, atau PostgreSQL — semuanya sudah dibundel
> di dalam container Docker.

---

## 2. Pasang Docker (Windows / macOS / Linux)

### Windows

1. Buka <https://www.docker.com/products/docker-desktop/> → **Download for Windows**.
2. Jalankan installer → ikuti default → **Restart komputer** bila diminta.
3. Setelah restart, buka Docker Desktop dan tunggu sampai ikon paus di pojok kanan
   bawah berubah jadi **animasi diam** (status *running*).

> Wajib: fitur **WSL 2** aktif (installer biasa mengaktifkannya otomatis).
> Bila diminta, aktifkan dulu *Virtual Machine Platform* lalu restart.

### macOS

1. Buka <https://www.docker.com/products/docker-desktop/> → **Download for Mac**.
2. Seret ikon Docker ke folder **Applications** → buka Docker Desktop.
3. Tunggu ikon paus di menu bar berhenti bergerak.

### Linux

```bash
# Ubuntu / Debian
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker "$USER"
newgrp docker          # supaya tidak perlu sudo

# AlmaLinux / RockyLinux / CentOS
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
newgrp docker
```

### Cek Docker sudah siap

```bash
docker --version      # harus muncul versi, mis. Docker version 28.x
docker compose version   # harus muncul juga
```

Kalau `docker: command not found`, Docker belum terpasang atau terminal belum
di-restart.

---

## 3. Siapkan Aplikasi

Folder aplikasi ini sudah berada di komputer Anda (mis. `erapor-smk-vlinux`).
Masuk ke foldernya dan beri izin eksekusi:

```bash
cd erapor-smk-vlinux
chmod +x run.sh
```

> Folder ini adalah hasil bongkaran installer resmi Windows
> `Instaler e-Rapor SMK Versi 2025.1.exe` — **installer Windows-nya tidak
> perlu dijalankan sama sekali**, dan file `.exe` tidak ikut di dalam folder ini.

---

## 4. Jalankan Aplikasi (Pertama Kali)

Cukup satu perintah:

```bash
./run.sh
```

Tunggu **3–10 menit** pada pemakaian pertama (mengunduh image + impor database).
Proses selesai ketika muncul kira-kira:

```
✅ … (run.sh menyelesaikan langkah [3/3] Success!)
👉 http://localhost:3154
```

> **Jangan tutup terminal** selama aplikasi dipakai (atau jalankan ulang
> `./run.sh` setelah terminal ditutup).

Impor database pertama kali membutuhkan waktu **10–30 detik** di latar belakang.
Bila halaman masih kosong/error saat pertama dibuka, tunggu sebentar lalu muat ulang.

---

## 5. Cek Berhasil atau Tidak

1. Buka browser → **http://localhost:3154**
2. Login:

   | Field | Isi |
   |-------|-----|
   | Sekolah | **Belum Ada Sekolah** *(normal untuk instalasi baru — lihat langkah 7)* |
   | Semester | **2025/2026 Genap** |
   | Username | `administrator` |
   | Password | `administrator` |

3. Jika muncul notifikasi **"Login Sukses"** lalu masuk ke dashboard admin → **berhasil**.

### Cek dari terminal (opsional)

```bash
docker ps
# harus ada 2 container: erapor-smk-web dan erapor-smk-db, status Up

curl -s -o /dev/null -w "%{http_code}\n" http://localhost:3154/
# harus angka 200
```

---

## 6. Berhentikan & Menjalankan Lagi

| Aksi | Perintah |
|------|----------|
| Berhenti (data **tetap tersimpan**) | `docker compose down` |
| Jalankan lagi | `./run.sh` |
| Lihat log | `docker logs -f erapor-smk-web` |
| Matikan total | `docker compose down` lalu tutup terminal |

> ⚠️ **Salah kaprah umum:** `docker compose down -v` atau `docker volume rm` akan
> **menghapus seluruh data rapor**. Jangan dijalankan kalau tidak ingin reset total.

---

## 7. Setelah Login Pertama: Tarik Data Dapodik

Kondisi ini **sama persis dengan installer Windows baru**: database masih kosong,
sehingga pilihan **Sekolah** berisi *"Belum Ada Sekolah"*.

> **Alternatif untuk sekadar mencoba:** bundle menyediakan data dummy
> ([`docs/seed-contoh.sql`](docs/seed-contoh.sql)) — 1 sekolah contoh, akun
> `guru1`/`guru123` dan `siswa1`/`siswa123`, kelas X RPL 1. Terapkan sekali:
>
> ```bash
> docker exec -i erapor-smk-db psql -U postgres -p 54975 \
>   -d db_neweraporsmk < docs/seed-contoh.sql
> ```
>
> Lalu muat ulang login — **Sekolah** kini berisi **SMK NEGERI 1 CONTOH** dan
> seluruh menu per peran muncul. Agar generate rapor bisa jalan, unggah juga
> logo pemda/logo sekolah/ttd kepala sekolah/kop lewat menu logo/TTD
> (file contoh ada di `public/images/sekolah/40123456_*.png`).
> Untuk kembali bersih: `docker compose down -v && ./run.sh` (jangan jalankan seed).
> Untuk pemakaian sungguhan di sekolah Anda, tetap gunakan jalur Dapodik berikut.

Untuk mulai memakai aplikasi pada sekolah Anda:

1. Login sebagai `administrator` (langkah 5).
2. **Atur webservice Dapodik** (alamat/port/token sesuai Dapodik sekolah Anda)
   → **tes koneksi**.
3. **Ambil semester**, lalu **ambil semua data** Dapodik.
4. Ulangi login — pilihan **Sekolah** kini berisi sekolah Anda.

Langkah bergambar lengkap ada di **Panduan Aplikasi e-Rapor SMK Versi 2025.1**,
tersedia juga di dalam aplikasi pada `public/file_panduan/panduan.pdf`
(setelah login: menu panduan), atau unduh dari laman Direktorat SMK.

> Aplikasi pendamping lain yang bekerja langsung ke database ini memakai
> koneksi: `host=erapor-smk-db port=54975 user=postgres password='rsp_2025dev_rebornrapor25#' dbname=db_neweraporsmk`
> (dari container lain di jaringan `erapor-smk`), atau `host=127.0.0.1` port `54975`
> bila aplikasi berjalan langsung di komputer host. Penjelasan lengkap di
> README bagian [Menghubungkan Aplikasi Lain](README.md#-menghubungkan-aplikasi-lain-ke-database).

---

## 8. Masalah Umum

### `./run.sh: Permission denied`

```bash
chmod +x run.sh
```

### `docker: command not found` / `Cannot connect to the Docker daemon`

- Docker belum terpasang, atau **Docker Desktop belum dibuka** (Windows/macOS).
- Linux: `sudo systemctl start docker`

### `port is already allocated` / port 3154 dipakai

Aplikasi lain memakai port itu. Ubah di `docker-compose.yml` baris
`- "3154:3154"` → `- "4154:3154"`, lalu `./run.sh` dan buka `http://localhost:4154`.
(Jangan ubah port internal Apache di `Dockerfile`; cukup petakan port host-nya.)

### `connection refused` / HTTP 500 saat pertama kali

Database belum selesai diimpor. Tunggu 10–30 detik lalu muat ulang halaman;
bila masih gagal, jalankan `./run.sh` lagi.

### Halaman error 500 / koneksi database gagal

```bash
docker ps                     # kedua container harus Up
docker logs --tail 50 erapor-smk-db
docker logs --tail 50 erapor-smk-web
```

### Lupa akun login

Default selalu: `administrator` / `administrator`. Bila sudah diubah, akun
hanya bisa diatur ulang dari dalam aplikasi oleh administrator lain, atau
dengan reset total (langkah 9 — semua data hilang).

### Mengubah password database

1. Ubah `database.default.password` **dan** `POSTGRES_PASSWORD` di `.env`
   (keduanya harus sama).
2. Berhenti dan nyalakan lagi: `docker compose down && docker compose up -d`
   — **catatan:** password PostgreSQL hanya berubah bila volume database
   dibuat baru (`docker compose down -v`). Untuk volume yang sudah ada,
   ubah juga password-nya di dalam PostgreSQL:
   `docker exec erapor-smk-db psql -U postgres -p 54975 -c "ALTER USER postgres PASSWORD 'password-baru';"`

---

## 9. Menghapus / Reset Total

> ⚠️ **Semua data rapor akan hilang permanen.** Backup dulu bila perlu:
> `docker exec erapor-smk-db pg_dump -U postgres -p 54975 -Fc db_neweraporsmk > backup.dump`

```bash
docker compose down -v        # container + database (volume) ikut terhapus
```

Untuk menghapus juga file sisa:

```bash
cd ..
rm -rf erapor-smk-vlinux
```

---

## 10. Pertanyaan yang Sering Ditanyakan

**Q: Data saya tersimpan di mana?**
A: Di Docker *volume* bernama `erapor-smk-vlinux_pgdata`. Aman selama Anda tidak
menjalankan `docker compose down -v` atau `docker volume rm`.

**Q: Harus online terus?**
A: Tidak. Online hanya saat unduh image Docker pertama kali. (Tarik/kirim data
Dapodik tentu membutuhkan jaringan ke komputer Dapodik Anda, sama seperti di Windows.)

**Q: Bisa jalan di server (tanpa layar)?**
A: Bisa — jalankan langkah yang sama, lalu akses dari komputer lain memakai
`http://IP_SERVER:3154`.

**Q: Kenapa ada 2 container?**
A: `erapor-smk-db` = database (PostgreSQL 14), `erapor-smk-web` = aplikasi
(Apache + PHP 8.2 + CodeIgniter 4). Sengaja dipisah agar data aman saat aplikasi
di-update. Keduanya berbagi satu tumpukan jaringan sehingga aplikasi membaca
database di `localhost:54975` — persis seperti installer Windows-nya.

**Q: Apa bedanya dengan installer Windows resmi?**
A: Isi aplikasinya tidak diubah sama sekali (terverifikasi identik byte-to-byte
dengan hasil ekstraksi installer). Yang diganti hanya *cara menjalankannya*:
Apache/PHP/PostgreSQL versi Windows di dalam installer digantikan container
Linux dengan versi yang setara (PHP 8.2, PostgreSQL 14, ionCube Loader Linux).

**Q: Aman tidak aplikasinya?**
A: Ini aplikasi resmi dari bundle Windows e-Rapor SMK 2025.1 — ionCube dan
seluruh kode asli ikut apa adanya, dijalankan di Linux tanpa Wine/emulator.

---

## 📄 Lisensi & Atribusi

Lihat bagian [Lisensi & Atribusi](README.md#-lisensi--atribusi) di README.
