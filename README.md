# Administrasi Masjid At-Tajri — GitHub Pages + Supabase

Aplikasi web responsif dari file yang Anda unggah: Dashboard saldo dan progres pembangunan, data pengurus, donatur, dana masuk, dana keluar, inventaris, laporan, ekspor CSV, dan cetak/PDF.

## A. Siapkan Supabase
1. Gunakan proyek Supabase yang memang akan dipakai aplikasi. Jangan menghapus proyek lama.
2. Cadangkan database bila sudah berisi data.
3. Buka Supabase → SQL Editor → New query.
4. Salin dan jalankan `supabase/schema.sql`. Jika tabel dengan nama sama sudah ada, periksa struktur dan kebijakannya dahulu; jangan menimpa data.

## B. Buat akun administrator
1. Supabase → Authentication → Users → Add user.
2. Buat pengguna dengan email yang Anda kuasai dan password baru.
3. Salin UUID/ID pengguna.
4. Di SQL Editor jalankan (ganti UUID dan nama):
   `insert into public.profiles(id,username,full_name,role,active) values ('UUID_AUTH_USER','adminmasjid','Administrator Masjid','admin',true);`
5. Login aplikasi menggunakan email dan password tadi.

## C. Hubungkan index.html
1. Supabase → Project Settings → API.
2. Salin Project URL dan publishable key (atau anon key lama).
3. Di GitHub buka `index.html` → ikon pensil/Edit.
4. Ganti `ISI_SUPABASE_PROJECT_URL` dan `ISI_SUPABASE_PUBLISHABLE_OR_ANON_KEY`.
5. Commit changes.

**Jangan pernah memasukkan `service_role` key ke HTML/GitHub atau membagikannya.**

## D. Terbitkan melalui GitHub Pages
1. Buka repositori GitHub → Settings → Pages.
2. Build and deployment: Deploy from a branch.
3. Pilih branch `main`, folder `/(root)`, lalu Save.
4. Tunggu publikasi, kemudian buka URL GitHub Pages yang ditampilkan.

## Peran
- admin: semua modul.
- ketua: semua modul dan progres.
- bendahara: dana masuk/keluar.
- sekretaris: pengurus, donatur, inventaris.
- pengurus: hanya membaca data.

## Catatan penting
File awal memakai username yang diubah menjadi email domain `.invalid`; cara itu menyulitkan pemulihan akun. Paket ini mengganti login menjadi email/password Supabase Auth agar alur pemulihan akun dapat memakai email terdaftar. Baris `profiles` harus memiliki UUID yang sama dengan user di Authentication.
SQL adalah skema awal untuk proyek baru. Tinjau RLS dan uji dengan akun tiap peran sebelum digunakan untuk data keuangan sebenarnya. Ekspor CSV dan buat cadangan berkala.
