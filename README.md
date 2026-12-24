# Pengumpulan UAS Pemrograman Web Dasar

## Identitas Mahasiswa

- **Nama:** Febriyan Nugroho
- **NIM:** 2405101098
- **Kelas:** 5E
- **Program Studi:** Teknik Informatika
- **Mata Kuliah:** Pemrograman Web Dasar
- **Tahun Akademik:** 2026

## Deskripsi Aplikasi

**REIONIA** adalah aplikasi web toko online untuk brand apparel unisex. Pengunjung dapat melihat katalog dan detail produk. Pelanggan yang sudah login dapat memilih warna dan ukuran, memasukkan produk ke keranjang, checkout, mengunggah bukti pembayaran, dan memantau status pesanan.

Admin memiliki dashboard untuk mengelola produk, kategori, stok, pesanan, pembayaran, pelanggan, dan laporan penjualan.

## Teknologi yang Digunakan

- **Frontend:** HTML5, CSS3, JavaScript vanilla
- **Backend:** PHP Native
- **Database:** PostgreSQL
- **Akses database:** PHP PDO
- **Tools:** Visual Studio Code, XAMPP, pgAdmin 4
- **Web server:** Apache (XAMPP)

## Fitur yang Diimplementasikan

1. **Autentikasi:** registrasi, login, logout, session, dan menu akun berbentuk pop up.
2. **Katalog produk:** kategori yang bisa digeser, pencarian, filter, pagination 15 produk per halaman, dan detail produk.
3. **Keranjang dan checkout:** pilihan warna, ukuran, alamat, serta kurir JNE, J&T, atau SiCepat.
4. **Pembayaran:** transfer BCA atau BRI dengan unggah bukti pembayaran.
5. **Akun pelanggan:** profil, buku alamat, riwayat, dan status pesanan.
6. **Dashboard admin:** ringkasan penjualan, grafik pesanan, produk terlaris, dan stok menipis.
7. **Pengelolaan toko:** kategori, produk, stok, pesanan dan resi, verifikasi pembayaran, pelanggan, dan laporan.
8. **Halaman informasi:** Tentang, Help Center, Privacy Policy, Cookie Policy, dan Terms & Conditions.
9. **Antarmuka responsif:** dapat digunakan di desktop dan ponsel.

## Struktur Folder

```text
2405101098-5E-PROJECT-php/
├── assets/
│   └── images/products/     # Foto produk
├── config/
│   └── koneksi.php          # Konfigurasi koneksi PostgreSQL
├── database/
│   └── reionia_db.sql       # Struktur tabel dan data awal
├── screenshots/             # Bukti hasil implementasi
├── css/
│   └── style.css
├── js/
│   └── script.js            # Logika tampilan
├── api.php                  # API data, autentikasi, dan transaksi
├── index.php                # Beranda
├── shop.php, product.php    # Katalog dan detail produk
├── cart.php, checkout.php, payment.php, order.php
├── login.php, register.php, account.php
├── admin*.php               # Halaman admin
├── about.php, help.php, privacy.php, cookies.php, terms.php
└── README.md
```

## Cara Instalasi dan Menjalankan Aplikasi

### Prasyarat

- XAMPP (Apache dan PHP) dengan ekstensi `pdo_pgsql` dan `pgsql` aktif.
- PostgreSQL dan pgAdmin 4.

### Langkah Instalasi

1. Clone repository ini, lalu pindahkan foldernya ke `C:\xampp\htdocs\`.
2. Aktifkan `extension=pdo_pgsql` dan `extension=pgsql` di `php.ini`, lalu jalankan Apache dan PostgreSQL.

### Import Database

1. Di pgAdmin, buat database kosong bernama `reionia_db`.
2. Buka **Query Tool** pada database itu, buka `database/reionia_db.sql`, lalu jalankan (F5).

### Konfigurasi Koneksi

1. Salin `config/koneksi.local.example.php` menjadi `config/koneksi.local.php`.
2. Isi password PostgreSQL kamu di file tersebut. Host, port, nama database, dan user ada di `config/koneksi.php`.

### Menjalankan Aplikasi

Buka `http://localhost/<nama-folder>/` di browser.

### Akun Demo

| Keterangan | Nilai |
|---|---|
| Admin | `admin@reionia.id` / `admin123` |
| Pelanggan | `pelanggan@reionia.id` / `user123` |

> Akun ini hanya untuk pengujian lokal.

## Database

- **DBMS:** PostgreSQL 18
- **Nama database:** `reionia_db`
- **File database:** `database/reionia_db.sql`
- **Tabel utama:** `users`, `addresses`, `categories`, `products`, `product_colors`, `product_stock`, `orders`, `order_items`

## Screenshot Hasil Implementasi

Screenshot disimpan di folder `screenshots/`: beranda, katalog, detail produk, keranjang, checkout, pembayaran, akun pelanggan, dan dashboard admin.

## Referensi

- [Dokumentasi PHP PDO](https://www.php.net/manual/en/book.pdo.php)
- [Dokumentasi PostgreSQL](https://www.postgresql.org/docs/)
- [Google Fonts](https://fonts.google.com/)
- Materi dan modul praktikum Pemrograman Web Dasar.
