# ThriftStore / PreLovedApp (UMKM Kelompok 2)

Aplikasi katalog **ThriftStore / PreLovedApp** berbasis **Flutter (Android)** dan **Supabase** (Auth, PostgreSQL, Storage) untuk jual-beli pakaian, sepatu, dan aksesoris bekas dengan pemisahan peran **Pembeli** dan **Penjual**.

## Fitur Utama

- **Autentikasi 2 Peran (Supabase Auth & RLS)**:
  - **Pembeli**: Melihat katalog barang preloved, detail produk, dan memfilter rentang harga.
  - **Penjual**: Mengelola katalog (tambah, ubah, hapus barang) sekaligus memotret kondisi fisik barang langsung dari kamera HP.
- **Kamera Real-Time In-App**: Ambil foto kondisi fisik barang langsung dari kamera perangkat, pratinjau hasil, kompresi otomatis, dan unggah ke Supabase Storage (`foto-barang`).
- **Filter Rentang Harga (Min–Max)**: Saring katalog barang berdasarkan rentang harga tertentu beserta state kosong (*empty state*).
- **Validasi Angka Positif Ketat**: Validasi sisi klien dan *database constraint* (`CHECK (harga > 0)` & `CHECK (stok > 0)`) untuk `harga` dan `stok`.
- **Desain UI/UX FigCraft**: File desain lengkap (`design/thriftstore_ui.figcraft`) dengan 4 halaman terpisah (*Design System*, *Auth*, *Sisi Penjual*, dan *Sisi Pembeli*).

## Struktur Proyek

```text
├── lib/                    # Kode Flutter (core, auth, catalog, camera, item_form)
├── test/                   # Unit & widget tests (validasi angka positif, filter harga)
├── supabase/migrations/    # Skema SQL tabel profiles & barang, RLS, dan Storage bucket
├── design/                 # File FigCraft & export preview PNG (auth, penjual, pembeli)
├── PRODUCT.md              # Spesifikasi produk
├── DESIGN.md               # Design system ("The Curated Rack" Material 3)
└── .env.example            # Template konfigurasi Supabase
```

## Cara Menjalankan

1. **Salin konfigurasi environment**:
   ```bash
   cp .env.example .env
   ```
   Isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari *Supabase Dashboard → Project Settings → API*.

2. **Jalankan migrasi database di Supabase**:
   Eksekusi isi file `supabase/migrations/001_init_thriftstore.sql` melalui *SQL Editor* di Supabase Dashboard.

3. **Install dependency dan jalankan aplikasi**:
   ```bash
   flutter pub get
   flutter run
   ```

4. **Jalankan pengujian**:
   ```bash
   flutter analyze
   flutter test
   ```
