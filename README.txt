RSCL — SECURE REBUILD
=====================

ISI PAKET
- index.html : tampilan website RSCL
- schema.sql : struktur database + aturan keamanan (RLS)
- README.txt : panduan setup

PENTING TENTANG KODE ADMIN
--------------------------
Kode yang kamu kirim di chat jangan ditanam di HTML/JavaScript. Semua kode di
frontend publik bisa dibaca orang. Jangan gunakan kode itu sebagai password
akun utama. Untuk keamanan, buat password akun Supabase yang baru dan rahasia.

Sistem pada versi ini:
- Pengunjung: bisa melihat daftar level.
- Admin: bisa menambah, ban/unban, dan menghapus level.
- Owner: semua hak admin + satu-satunya yang bisa mengubah role akun.
- Akun baru otomatis menjadi visitor, tidak otomatis menjadi admin.
- Izin ditolak oleh database jika bukan admin/owner, walaupun orang mengubah
  tampilan HTML lewat browser.

LANGKAH SETUP
-------------

1. Buat project Supabase di https://supabase.com/dashboard
   Simpan database password secara pribadi. Jangan kirim ke chat.

2. Buat akun Owner:
   Supabase Dashboard > Authentication > Users > Add user.
   Masukkan email kamu dan password baru yang kuat. Jika tersedia, pilih
   konfirmasi email sesuai kebutuhan project.

3. Jalankan database:
   Buka SQL Editor > New query.
   Salin seluruh isi file schema.sql, lalu tekan Run.

4. Jadikan akun kamu Owner (hanya sekali):
   Buka Authentication > Users, salin User UID milik akun kamu.
   Di SQL Editor jalankan perintah ini, ganti UID dengan UID milikmu:

   update public.profiles
   set role = 'owner'
   where id = 'PASTE-USER-UID-DI-SINI';

   Pastikan hasilnya mengubah tepat satu baris. Jangan jadikan akun lain owner.

5. Hubungkan website:
   Buka Project Settings > API.
   Salin Project URL dan publishable key (atau anon public key).
   Buka index.html dengan editor teks.
   Ganti:
     PASTE_SUPABASE_PROJECT_URL_HERE
     PASTE_SUPABASE_PUBLISHABLE_OR_ANON_KEY_HERE
   dengan nilai dari project kamu.
   Hanya gunakan publishable/anon key di website. JANGAN gunakan
   service_role/secret key atau database password.

6. Tes lokal:
   Buka index.html di browser. Pengunjung seharusnya bisa melihat daftar.
   Login memakai akun Owner. Coba tambah level.

7. Publikasikan:
   Upload index.html ke repository GitHub kamu dan aktifkan GitHub Pages.
   File schema.sql dan README.txt boleh disimpan di repo privat/lokal;
   jangan unggah kredensial atau password.

MENAMBAH ADMIN
--------------
Buat akun admin melalui Supabase Authentication > Users > Add user.
Setelah akun dibuat, ambil User UID dan jalankan perintah ini di SQL Editor
sebagai Owner/project administrator:

update public.profiles
set role = 'admin'
where id = 'PASTE-USER-UID-DI-SINI';

Untuk mencabut akses admin:
update public.profiles
set role = 'visitor'
where id = 'PASTE-USER-UID-DI-SINI';

Jangan berikan akses Dashboard Supabase kepada admin biasa. Owner yang mengatur
role melalui Dashboard/SQL Editor.

TENTANG KODE UNDANGAN
---------------------
Kode undangan yang disebut di chat tidak dimasukkan ke file ini. Menaruh kode
di frontend atau sekadar menyimpan hash di frontend tetap bisa dibongkar/
diserang. Versi aman ini memakai akun yang dibuat dan diberi role oleh Owner.
Jika nanti ingin alur kode undangan otomatis, perlu dibuat server-side Edge
Function dengan secret yang disimpan di Supabase, bukan di index.html.

BATASAN
-------
Ini starter website yang perlu kamu hubungkan dan deploy sendiri. Aku tidak
bisa menerbitkan ke akun GitHub/Supabase kamu tanpa akses yang kamu lakukan
sendiri. Jangan pernah mengirim password, database password, service_role key,
atau secret key ke siapa pun termasuk lewat chat.
