---
name: thriftstore-architecture
description: Arsitektur utama dan panduan setup aplikasi ThriftStore / PreLovedApp (UMKM & Jasa) menggunakan Flutter (Dart) dan Supabase di Android Studio. Gunakan skill ini saat menginisialisasi project, menyusun struktur folder, mengonfigurasi pubspec.yaml, setup Supabase, routing antar layar 2 role (Pembeli & Penjual), atau membangun kerangka UI katalog barang bekas (pakaian, sepatu, aksesoris).
---

# ThriftStore / PreLovedApp — Arsitektur & Setup Project

Skill ini menjadi fondasi bagi seluruh pengembangan aplikasi **ThriftStore / PreLovedApp** (domain UMKM & Jasa: katalog barang bekas layak pakai untuk pakaian, sepatu, dan aksesoris) menggunakan **Flutter (Dart)** dan **Supabase**.

## Kriteria Inti Aplikasi (Wajib Terpenuhi)

| Aspek | Spesifikasi Wajib |
|---|---|
| Domain | UMKM & Jasa — **ThriftStore / PreLovedApp** |
| Cakupan Produk | Katalog barang bekas layak pakai (**pakaian, sepatu, aksesoris**) |
| Field Data Wajib | `nama_barang`, `harga`, `stok`, `foto_barang` |
| Fitur Hardware | Memotret kondisi fisik barang secara **real-time dari kamera HP** |
| Fitur Logika & Validasi | **Filter rentang harga** & **validasi angka positif** |
| Autentikasi | 2 Role (**Pembeli** & **Penjual**) via Supabase Auth + `profiles` |
| Tech Stack | Flutter (Dart) + Supabase (Auth, PostgreSQL Database & Storage) |

## Peta Skill Modular

Gunakan skill pendamping sesuai fitur yang sedang dikerjakan:
- **UI/UX Design (FigCraft MCP)**: `.agents/skills/thriftstore-figcraft-design/SKILL.md` — perancangan design system, layar Android Material 3 (`412×915`), verifikasi visual `screenshot`, dan handoff token ke Flutter lewat MCP FigCraft.
- **Data & Supabase**: `.agents/skills/thriftstore-supabase-data/SKILL.md` — skema SQL PostgreSQL (`profiles`, `barang`), RLS 2 role, CRUD Supabase, dan upload/hapus `foto_barang` di Supabase Storage.
- **Kamera Real-Time**: `.agents/skills/thriftstore-realtime-camera/SKILL.md` — integrasi kamera langsung HP, izin Android, lifecycle, preview foto kondisi fisik, dan kompresi gambar.
- **Katalog, Filter & Validasi**: `.agents/skills/thriftstore-catalog-filter-validation/SKILL.md` — filter rentang harga, validasi angka positif ketat, tampilan katalog, dan unit test.

## Struktur Folder yang Direkomendasikan

Gunakan struktur *feature-first* yang bersih dan mudah dikerjakan berkelompok:

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/
│   │   └── supabase_config.dart         # SUPABASE_URL & SUPABASE_ANON_KEY (--dart-define / .env)
│   ├── constants/
│   │   └── app_constants.dart           # Nama tabel, bucket storage, kategori preloved
│   ├── theme/
│   │   └── app_theme.dart               # Tema visual ThriftStore / PreLoved (selaras DESIGN.md)
│   ├── utils/
│   │   ├── currency_formatter.dart      # Format Rupiah (Rp 75.000)
│   │   └── positive_number_validator.dart
│   └── widgets/
│       └── empty_state_widget.dart
└── features/
    ├── auth/
    │   ├── data/
    │   │   ├── models/user_profile_model.dart # role: pembeli | penjual
    │   │   └── repositories/auth_repository.dart
    │   └── presentation/
    │       ├── providers/auth_provider.dart
    │       └── screens/
    │           ├── login_screen.dart
    │           └── register_screen.dart
    ├── catalog/
    │   ├── data/
    │   │   ├── models/barang_model.dart
    │   │   └── repositories/barang_repository.dart
    │   ├── presentation/
    │   │   ├── providers/catalog_provider.dart
    │   │   ├── screens/catalog_screen.dart
    │   │   ├── screens/barang_detail_screen.dart
    │   │   └── widgets/
    │   │       ├── barang_card.dart
    │   │       └── price_range_filter_sheet.dart
    ├── item_form/
    │   └── presentation/
    │       └── screens/barang_form_screen.dart
    └── camera/
        └── presentation/
            ├── screens/realtime_camera_screen.dart
            └── screens/photo_preview_screen.dart
```

## Dependensi Standar (`pubspec.yaml`)

Gunakan paket minimal yang stabil dan relevan:
- **Supabase**: `supabase_flutter` (sudah mencakup Auth, PostgreSQL client, Realtime, dan Storage dalam 1 paket!)
- **Environment Config**: `flutter_dotenv` (opsional, atau gunakan `String.fromEnvironment` via `--dart-define`)
- **Kamera & Gambar**: `camera`, `path_provider`, `path`, `flutter_image_compress`, `cached_network_image`
- **Permission**: `permission_handler`
- **State Management**: `provider` (ringan, mudah dipahami untuk kerja tim di Android Studio)
- **Formatting**: `intl` (untuk format Rupiah `id_ID`)

## Setup Supabase & Android Studio

1. Pastikan `minSdk` di `android/app/build.gradle(.kts)` minimal **21** (disarankan **23** agar kompatibel dengan `camera` dan plugin Android terbaru).
2. Buat project di [Supabase Dashboard](https://supabase.com/dashboard), lalu jalankan skrip SQL tabel `profiles`, `barang`, RLS, dan bucket `foto-barang` dari skill `thriftstore-supabase-data`.
3. Ambil **Project URL** dan **anon public key** dari *Project Settings → API*, lalu simpan di `.env` (jangan commit ke Git) atau kirim lewat `--dart-define`.
4. Inisialisasi Supabase di `main.dart` sebelum `runApp`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(const ThriftStoreApp());
}
```

5. Pastikan `android/app/src/main/AndroidManifest.xml` memiliki `<uses-permission android:name="android.permission.INTERNET" />` selain izin kamera.

## Panduan Arah Visual & UX (UMKM Preloved)

- **Identitas visual**: Hangat, kurasi rapi, fokus pada foto asli kondisi barang (palet `#FAF8F5`, surface `#FFFFFF`, aksen forest green `#2E5A44`, terracotta `#A65332` untuk stok terbatas — rujuk `DESIGN.md`).
- **Hierarki kartu barang**:
  1. Foto barang rasio konsisten (`4:3`) yang tajam dan tidak terpotong aneh.
  2. `nama_barang` (maks 2 baris, `TextOverflow.ellipsis`).
  3. `harga` menonjol dengan format `Rp` dan `tabularFigures`.
  4. Indikator `stok` (badge jelas, mis. `Stok: 2`) dan kategori (`Pakaian`, `Sepatu`, `Aksesoris`).
- **Navigasi 2 Role**:
  - **Auth**: `LoginScreen` & `RegisterScreen` (pilih role **Pembeli** atau **Penjual**).
  - **Katalog**: Sama-sama punya pencarian, chip kategori, dan **Filter Rentang Harga**; khusus **Penjual** menampilkan FAB **"+ Tambah"**.
  - **Form & Kamera (khusus Penjual)**: `BarangFormScreen` → `RealtimeCameraScreen` → `PhotoPreviewScreen`.
  - **Detail Barang**: Pembeli melihat info & CTA minat; Penjual melihat tombol **Edit Barang** & **Hapus**.

## Checklist Kesiapan Fondasi

- [ ] Project Flutter terinisialisasi dan bisa `flutter run` di Android Studio.
- [ ] `Supabase.initialize` berjalan tanpa error dan terhubung ke project Supabase.
- [ ] Seluruh nama field wajib (`nama_barang`, `harga`, `stok`, `foto_barang`) konsisten antara SQL, model Dart, dan UI.
- [ ] State management (`AuthProvider` & `CatalogProvider`) terdaftar di root app via `MultiProvider`.
