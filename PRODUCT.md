# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

Flutter (Dart) + Supabase (Supabase Auth, PostgreSQL Database & Supabase Storage), developed in Android Studio.

## Users

Dua peran pengguna utama di ponsel Android:
- **Penjual (UMKM Thrift Shop)**: mengelola katalog barang preloved, memotret kondisi fisik barang secara real-time dari kamera HP, menambah, mengubah, dan menghapus data barang.
- **Pembeli**: masuk untuk menjelajahi katalog barang bekas layak pakai (pakaian, sepatu, aksesoris), melihat foto kondisi fisik & stok, serta memfilter barang berdasarkan rentang harga.

## Product Purpose

Menyediakan katalog digital barang bekas layak pakai (**ThriftStore / PreLovedApp**) dengan autentikasi 2 role (**Pembeli & Penjual**) yang memungkinkan penjual memotret kondisi fisik barang secara real-time langsung dari kamera HP, mencatat data barang yang valid (`nama_barang`, `harga`, `stok`, `foto_barang`), serta memungkinkan pembeli dan penjual memfilter koleksi berdasarkan rentang harga secara cepat dan akurat.

## Positioning

Transparansi kondisi fisik nyata dari kamera langsung HP — dipadukan dengan pemisahan hak akses 2 role, validasi angka positif ketat, dan filter rentang harga instan — sehingga stok satuan barang preloved (yang tiap unitnya unik) selalu tercatat rapi dan bebas salah input.

## Operating Context

- Pemotretan barang dilakukan oleh **Penjual** di meja toko atau ruang berdaya cahaya alami/lampu ruangan menggunakan kamera belakang HP Android.
- Pengelolaan katalog dan pencarian rentang harga dilakukan satu tangan pada layar ponsel Android (`412×915` dp kelas umum).
- Data dan autentikasi tersinkronisasi melalui **Supabase** (Supabase Auth untuk login/registrasi, PostgreSQL untuk tabel `profiles` dan `barang` beserta Row Level Security, serta Supabase Storage bucket `foto-barang` untuk `foto_barang`).

## Capabilities and Constraints

- **Autentikasi & 2 Role**:
  - Login & Registrasi (Email + Password) dengan pilihan role `penjual` atau `pembeli` tersimpan di tabel PostgreSQL `profiles`.
  - **Pembeli**: melihat katalog, mencari & memfilter rentang harga, melihat detail barang (tanpa akses tambah/edit/hapus).
  - **Penjual**: seluruh akses lihat/filter ditambah potret kamera real-time, tambah, ubah, dan hapus barang.
- **Kategori produk**: Pakaian, Sepatu, Aksesoris (barang bekas layak pakai).
- **Field data wajib (persis)**: `nama_barang` (text), `harga` (int > 0, Rupiah), `stok` (int > 0), `foto_barang` (URL publik HTTPS dari Supabase Storage).
- **Fitur hardware wajib**: Memotret kondisi fisik barang secara real-time langsung dari kamera HP (in-app live camera, tanpa menggantungkan galeri sebagai alur utama).
- **Fitur logika wajib**:
  - Filter rentang harga (min, max, min–max inklusif, preset cepat, reset, dan penolakan `min > max`).
  - Validasi angka positif ketat (`> 0`) pada `harga`, `stok`, dan input filter rentang harga (menolak kosong, huruf, nol, dan angka negatif).
- **Bahasa antarmuka**: Bahasa Indonesia yang ringkas, lugas, dan kontekstual UMKM.

## Product Principles

1. **Foto Fisik Jadi Pusat Bukti**: Setiap kartu dan detail barang memberi porsi visual utama pada foto asli hasil kamera, bukan dekorasi berlebihan.
2. **Validasi Mencegah Salah Input Sebelum Terkirim**: Input angka negatif, nol, atau rentang terbalik ditolak jelas tepat di sumbernya dengan pesan perbaikan yang spesifik.
3. **Alur Cepat Satu Tangan di Android**: Mengikuti pola Material Design 3 yang familier (Top App Bar, Filter Chip, Modal Bottom Sheet, satu FAB utama) agar operasional toko berjalan cepat.
4. **Filter Selalu Terlihat Statusnya**: Ketika filter rentang harga aktif, indikator ringkas dan tombol reset cepat selalu tampak jelas di katalog.

## Accessibility & Inclusion

- Target sentuh minimum `48×48 dp` dengan jarak antar kontrol minimal `8 dp`.
- Kontras teks isi minimal `4.5:1` dan teks besar minimal `3:1`, termasuk pada overlay kamera dan state error.
- Numerik harga menggunakan angka tabular (`tabularFigures`) dan format Rupiah konsisten (`Rp 145.000`).
