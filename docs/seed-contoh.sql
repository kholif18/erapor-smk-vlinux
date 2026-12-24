-- =====================================================================
--  Seed data CONTOH e-Rapor SMK 2025.1 (HANYA untuk uji coba lokal)
-- =====================================================================
--  Membuat 1 sekolah, 1 PTK guru (guru1/guru123, juga wali kelas X RPL 1),
--  1 siswa (siswa1/siswa123), 1 rombel, dan 1 pembelajaran Matematika,
--  agar seluruh menu per peran (Admin/Guru/Siswa) muncul.
--
--  Prasyarat: database sudah terisi dump installer (db-init/*.sql).
--  Cara pakai (dari folder bundle):
--    docker exec -i erapor-smk-db psql -U postgres -p 54975 \
--      -d db_neweraporsmk < docs/seed-contoh.sql
--
--  Setelah seed, generate rapor juga membutuhkan logo/ttd/kop:
--  login administrator -> menu logo/TTD sekolah -> unggah logo pemda,
--  logo sekolah, ttd kepala sekolah, dan kop (file contoh 1x1 disertakan
--  di public/images/sekolah/40123456_*.png). Tanpa itu generate rapor
--  berhenti dengan pesan "Logo Pemda; belum lengkap".
--
--  Idempoten: boleh dijalankan ulang (ON CONFLICT DO NOTHING).
--  Hapus data contoh: kosongkan volume dengan
--    docker compose down -v && ./run.sh
--  lalu JANGAN jalankan file ini (kembali ke kondisi fresh installer).
-- =====================================================================

BEGIN;

-- Sekolah contoh --------------------------------------------------------
INSERT INTO public.tabel_sekolah
  (sekolah_id, nama, npsn, nss, alamat, kd_pos, telepon, kelurahan,
   kecamatan, kab_kota, propinsi, email, nm_kepsek, nip_kepsek,
   status_kepemilikan_id, jenjang)
VALUES
  ('11111111-1111-4111-8111-111111111111', 'SMK NEGERI 1 CONTOH',
   '40123456', '30123456', 'Jl. Contoh Pendidikan No. 1', '80226',
   '0361000000', 'Contoh', 'Contoh', 'Badung', 'Bali',
   'info@smkn1contoh.sch.id', 'Kepala Sekolah Contoh',
   '197001011995031001', 1, 'SMK')
ON CONFLICT DO NOTHING;

-- PTK guru contoh --------------------------------------------------------
INSERT INTO public.tabel_ptk
  (ptk_id, nama, nip, jenis_ptk_id, jenis_kelamin, tempat_lahir,
   tanggal_lahir, nuptk, alamat_jalan, status_keaktifan_id, soft_delete)
VALUES
  ('22222222-2222-4222-8222-222222222222', 'Guru Contoh, S.Pd.',
   '198001012005011001', 1, 'L', 'Contoh', DATE '1980-01-01',
   '1234567890123456', 'Jl. Contoh No. 2', 1, 0)
ON CONFLICT DO NOTHING;

INSERT INTO public.tabel_ptk_pelengkap
  (ptk_pelengkap_id, ptk_id, nip_niy)
VALUES
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
   '22222222-2222-4222-8222-222222222222', '198001012005011001')
ON CONFLICT DO NOTHING;

INSERT INTO public.tabel_ptk_terdaftar
  (ptk_terdaftar_id, ptk_id, tahun_ajaran_id, soft_delete, sekolah_id)
VALUES
  ('22222222-2222-4222-8222-22222222222a',
   '22222222-2222-4222-8222-222222222222', '2025', 0,
   '11111111-1111-4111-8111-111111111111')
ON CONFLICT DO NOTHING;

-- Akun guru contoh (password guru123; hash = sha512(hex_sha512(pw)+salt))
INSERT INTO public.user_login
  (userid, password, nama, level, ptk_id, salt, is_active, email, thema)
VALUES
  ('guru1',
   '3afb89aaf369e857805fd7f08f6ada2745b3b0cd9ad118f7692f3f5b0419821d90ebb92719fe77450ffcaf9847452d523d84e5890c852127d0d93b142cd1d3b9',
   'Guru Contoh', 'Guru',
   '22222222-2222-4222-8222-222222222222',
   'ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12ab12',
   1, 'guru1@smkn1contoh.sch.id', 'smk-theme')
ON CONFLICT DO NOTHING;

-- Siswa contoh ------------------------------------------------------------
INSERT INTO public.tabel_siswa
  (peserta_didik_id, nis, nisn, nm_siswa, tempat_lahir, tanggal_lahir,
   jenis_kelamin, agama, alamat_siswa, telepon_siswa, diterima_tanggal,
   nm_ayah, nm_ibu, pekerjaan_ayah, pekerjaan_ibu)
VALUES
  ('33333333-3333-4333-8333-333333333333', '1001', '1234567890',
   'Siswa Contoh Satu', 'Contoh', DATE '2008-01-01', 'L', 'Islam',
   'Jl. Contoh No. 3', '081200000001', DATE '2024-07-15',
   'Ayah Contoh', 'Ibu Contoh', 'Wiraswasta', 'Ibu Rumah Tangga'),
  ('33333333-3333-4333-8333-333333333334', '1002', '1234567891',
   'Siswa Contoh Dua', 'Contoh', DATE '2008-02-02', 'P', 'Islam',
   'Jl. Contoh No. 4', '081200000002', DATE '2024-07-15',
   'Ayah Contoh', 'Ibu Contoh', 'Wiraswasta', 'Ibu Rumah Tangga')
ON CONFLICT DO NOTHING;

INSERT INTO public.tabel_siswa_pelengkap
  (pelengkap_siswa_id, peserta_didik_id, status_dalam_kel, anak_ke,
   sekolah_asal, diterima_kelas)
VALUES
  ('cccccccc-cccc-4ccc-8ccc-ccccccccccc1',
   '33333333-3333-4333-8333-333333333333', 'Anak Kandung', 1, 'SMP CONTOH', 'X'),
  ('cccccccc-cccc-4ccc-8ccc-ccccccccccc2',
   '33333333-3333-4333-8333-333333333334', 'Anak Kandung', 2, 'SMP CONTOH', 'X')
ON CONFLICT DO NOTHING;

INSERT INTO public.tabel_registrasi_pd
  (registrasi_id, peserta_didik_id, sekolah_id, jenis_pendaftaran_id, nipd,
   tanggal_masuk_sekolah, a_pernah_paud, a_pernah_tk, id_hobby, id_cita,
   last_update, soft_delete, last_sync, updater_id)
VALUES
  ('77777777-7777-4777-8777-777777777771',
   '33333333-3333-4333-8333-333333333333',
   '11111111-1111-4111-8111-111111111111', 1, '1001',
   DATE '2024-07-15', 0, 0, 1, 1, now(), 0, now(),
   '22222222-2222-4222-8222-222222222222'),
  ('77777777-7777-4777-8777-777777777772',
   '33333333-3333-4333-8333-333333333334',
   '11111111-1111-4111-8111-111111111111', 1, '1002',
   DATE '2024-07-15', 0, 0, 1, 1, now(), 0, now(),
   '22222222-2222-4222-8222-222222222222')
ON CONFLICT DO NOTHING;

-- Akun siswa contoh (password siswa123)
INSERT INTO public.user_login
  (userid, password, nama, level, ptk_id, salt, is_active, email, thema)
VALUES
  ('siswa1',
   '22f41a572657cc88572514fea4c0e29864a099812ee97efc12449f9d8bb4ff3815f50e63c1711b9fd42e3ed2d2f5f74944c70c0d27a7c4f9f4a3ef29daa7d7b7',
   'Siswa Contoh Satu', 'Siswa',
   '33333333-3333-4333-8333-333333333333',
   'cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34cd34',
   1, 'siswa1@smkn1contoh.sch.id', 'smk-theme')
ON CONFLICT DO NOTHING;

-- Jurusan / paket kompetensi ---------------------------------------------
INSERT INTO public.tabel_jurusan
  (jurusan_id, nama_jurusan_sp, kurikulum, jurusan_sp_id, kurikulum_id, sekolah_id)
VALUES
  ('RPL', 'Rekayasa Perangkat Lunak', 'Kurikulum Merdeka',
   '55555555-5555-4555-8555-555555555555', 10623,
   '11111111-1111-4111-8111-111111111111')
ON CONFLICT DO NOTHING;

INSERT INTO public.tabel_paket_kompetensi
  (id_paket, sekolah_id, kd_paket, nama_paket_id, jurusan_id, kurikulum_id, status)
VALUES
  ('88888888-8888-4888-8888-888888888888',
   '11111111-1111-4111-8111-111111111111', 'RPL-2025',
   'Rekayasa Perangkat Lunak', 'RPL', 10623, 1)
ON CONFLICT DO NOTHING;

-- Kelas X RPL 1 (guru contoh sebagai wali kelas) --------------------------
INSERT INTO public.tabel_kelas
  (rombongan_belajar_id, sekolah_id, semester_id, jurusan_id, ptk_id,
   nm_kelas, tingkat_pendidikan_id, jenis_rombel, nama_jurusan_sp,
   jurusan_sp_id, kurikulum_id, program)
VALUES
  ('44444444-4444-4444-8444-444444444444',
   '11111111-1111-4111-8111-111111111111', '20252', 'RPL',
   '22222222-2222-4222-8222-222222222222', 'X RPL 1', 10, 1,
   'Rekayasa Perangkat Lunak',
   '55555555-5555-4555-8555-555555555555', 10623, 'Reguler')
ON CONFLICT DO NOTHING;

INSERT INTO public.tabel_anggotakelas
  (anggota_rombel_id, peserta_didik_id, rombongan_belajar_id, semester_id)
VALUES
  ('44444444-4444-4444-8444-444444444441',
   '33333333-3333-4333-8333-333333333333',
   '44444444-4444-4444-8444-444444444444', '20252'),
  ('44444444-4444-4444-8444-444444444442',
   '33333333-3333-4333-8333-333333333334',
   '44444444-4444-4444-8444-444444444444', '20252')
ON CONFLICT DO NOTHING;

-- Pembelajaran Matematika (guru contoh sebagai guru mapel) ----------------
INSERT INTO public.tabel_pembelajaran
  (pembelajaran_id, rombongan_belajar_id, mata_pelajaran_id, semester_id,
   ptk_terdaftar_id, status_di_kurikulum, nama_mata_pelajaran, is_dapo)
VALUES
  ('66666666-6666-4666-8666-666666666666',
   '44444444-4444-4444-8444-444444444444', 401000000, '20252',
   '22222222-2222-4222-8222-22222222222a', 1, 'Matematika (Umum)', 0)
ON CONFLICT DO NOTHING;

-- Tanggal rapor & setting SKL ----------------------------------------------
INSERT INTO public.tabel_tanggalrapor
  (tanggal_id, semester_id, tanggal, semester, tempat_ttd)
VALUES
  ('99999999-9999-4999-8999-999999999999', '20252', DATE '2025-12-19', 1, 'Contoh')
ON CONFLICT DO NOTHING;

INSERT INTO public.tabel_setskl
  (setskl_id, tahun_ajaran_id, judul_1, sekolah_id)
VALUES
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '2025',
   'SURAT KETERANGAN LULUS',
   '11111111-1111-4111-8111-111111111111')
ON CONFLICT DO NOTHING;

-- Referensi kurikulum (normalnya terisi dari tarik data Dapodik;
-- tanpa baris ini list_nilairapor error "nama_kurikulum on null") ----------
INSERT INTO public.tabel_kurikulum
  (kurikulum_id, nama_kurikulum, mulai_berlaku, sistem_sks, total_sks,
   jenjang_pendidikan_id, create_date, last_update, last_sync)
VALUES
  (10623, 'Kurikulum Merdeka', DATE '2024-01-01', 0, 0, 5, now(), now(), now()),
  (929, 'Kurikulum 2013', DATE '2013-01-01', 0, 0, 5, now(), now(), now()),
  (4, 'Kurikulum 2013', DATE '2013-01-01', 0, 0, 5, now(), now(), now())
ON CONFLICT DO NOTHING;

COMMIT;
