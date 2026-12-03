---
name: ThriftStore / PreLovedApp
description: Warm curated Android Material 3 design system for preloved clothing, shoes, and accessories catalog.
colors:
  primary: "#2E5A44"
  on-primary: "#FFFFFF"
  primary-container: "#D7EBE0"
  on-primary-container: "#123524"
  secondary: "#A65332"
  secondary-container: "#F7E1D7"
  on-secondary-container: "#4F200E"
  surface: "#FAF8F5"
  surface-container-lowest: "#FFFFFF"
  surface-container-low: "#F3EFE9"
  surface-container-high: "#E8E2D9"
  on-surface: "#1C1B19"
  on-surface-variant: "#5C5852"
  outline: "#8C857B"
  outline-variant: "#D4CEC4"
  error: "#BA1A1A"
  error-container: "#FFDAD6"
  on-error-container: "#410002"
  camera-scrim: "#111210"
typography:
  headline-small:
    fontFamily: "Inter, Roboto, sans-serif"
    fontSize: "24px"
    fontWeight: 600
    lineHeight: 1.33
    letterSpacing: "-0.02em"
  title-medium:
    fontFamily: "Inter, Roboto, sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.375
    letterSpacing: "-0.01em"
  title-small:
    fontFamily: "Inter, Roboto, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.42
    letterSpacing: "0em"
  body-medium:
    fontFamily: "Inter, Roboto, sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.42
    letterSpacing: "0em"
  label-medium:
    fontFamily: "Inter, Roboto, sans-serif"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.33
    letterSpacing: "0.01em"
rounded:
  sm: "8px"
  md: "12px"
  lg: "16px"
  sheet: "24px"
  pill: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.title-small}"
    rounded: "{rounded.md}"
    padding: "14px 20px"
    height: "48px"
  button-outlined:
    backgroundColor: "{colors.surface-container-lowest}"
    textColor: "{colors.on-surface}"
    typography: "{typography.title-small}"
    rounded: "{rounded.md}"
    padding: "14px 20px"
    height: "48px"
  chip-selected:
    backgroundColor: "{colors.primary-container}"
    textColor: "{colors.on-primary-container}"
    typography: "{typography.label-medium}"
    rounded: "{rounded.sm}"
    padding: "8px 14px"
    height: "36px"
  chip-default:
    backgroundColor: "{colors.surface-container-low}"
    textColor: "{colors.on-surface-variant}"
    typography: "{typography.label-medium}"
    rounded: "{rounded.sm}"
    padding: "8px 14px"
    height: "36px"
  card-barang:
    backgroundColor: "{colors.surface-container-lowest}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.lg}"
    padding: "12px"
  input-field:
    backgroundColor: "{colors.surface-container-lowest}"
    textColor: "{colors.on-surface}"
    typography: "{typography.body-medium}"
    rounded: "{rounded.md}"
    padding: "14px 16px"
    height: "52px"
  input-field-error:
    backgroundColor: "{colors.surface-container-lowest}"
    textColor: "{colors.error}"
    typography: "{typography.body-medium}"
    rounded: "{rounded.md}"
    padding: "14px 16px"
    height: "52px"
---

# Design System: ThriftStore / PreLovedApp

## Overview

**Creative North Star: "The Curated Rack"**

ThriftStore / PreLovedApp menghadirkan ketenangan butik kurasi barang preloved dalam kerangka kerja **Android Material Design 3** yang tegas dan cepat dioperasikan. Permukaan dibuat hangat dan netral seperti kertas linen alami sehingga warna denim pudar, patina kulit, dan detail kondisi fisik barang dari kamera HP langsung mencuri fokus tanpa bersaing dengan krom antarmuka.

Sebagai permukaan mode **Operate**, sistem ini mendahulukan keterbacaan instan, target sentuh lega, dan kejelasan status (filter aktif, ketersediaan stok, serta error validasi angka positif) di atas ornamen dekoratif.

**Key Characteristics:**
- Palet netral hangat (linen off-white & kartu putih bersih) agar foto produk asli tampil akurat warnanya.
- Aksen tunggal *Forest Green* untuk aksi utama dan status filter aktif, didampingi *Muted Terracotta* khusus sinyal stok terbatas.
- Komponen Material Design 3 autentik (Top App Bar, Filter Chip, Modal Bottom Sheet, Outlined TextField, satu FAB utama).
- Validasi angka positif yang eksplisit secara visual dengan kontras tinggi (`#BA1A1A`) dan teks pemulihan yang jelas.

## Colors

Palet *Warm Curated Thrift* yang terkendali — lebih dari 85% layar memakai netral hangat sehingga foto barang dan status operasional mudah dipindai.

### Primary
- **Deep Forest Green** (`#2E5A44`): Tombol aksi utama (`Simpan Barang`, `Terapkan Filter`, `Gunakan Foto`), FAB `+ Tambah`, dan indikator filter aktif.
- **Sage Wash** (`#D7EBE0`) dengan teks **Pine Ink** (`#123524`): Latar chip kategori terpilih, banner filter aktif, dan tombol tonal.

### Secondary
- **Muted Terracotta** (`#A65332`) & **Warm Clay Container** (`#F7E1D7` / `#4F200E`): Penanda stok terbatas (`Stok: 1`) atau highlight kondisi khusus; tidak digunakan sebagai tombol utama.

### Neutral
- **Warm Linen** (`#FAF8F5`): Latar utama semua layar katalog, form, dan detail.
- **Pure Canvas** (`#FFFFFF`): Kartu barang, modal bottom sheet, dan kolom input.
- **Oat Surface** (`#F3EFE9`) & **Sand Hairline** (`#E8E2D9`): Chip non-aktif, search field, divider, dan border kartu.
- **Charcoal Ink** (`#1C1B19`) & **Stone Muted** (`#5C5852`): Teks utama (`nama_barang`, `harga`) dan metadata (`stok`, label form).
- **Camera Darkroom** (`#111210`): Permukaan eksklusif layar kamera real-time dan pratinjau foto agar fokus penuh ke bidikan kondisi fisik barang.

### Semantic Error
- **Validation Crimson** (`#BA1A1A`) & **Soft Blush** (`#FFDAD6` / `#410002`): Border input, pesan helper error validasi angka positif (`harga <= 0`, `stok <= 0`, `min > max`), dan tombol hapus destruktif.

### Named Rules
**The Photo-First Neutral Rule.** Permukaan katalog dan kartu wajib tetap netral hangat; aksen `#2E5A44` hanya dipakai pada aksi primer dan status terpilih (≤10% area layar) agar tidak mengubah persepsi warna foto pakaian/sepatu.

## Typography

**Body & UI Font:** `Inter` (fallback `Roboto`, sans-serif)

**Character:** Satu keluarga sans-serif geometris-humanis dengan angka tabular (`tnum`) sehingga daftar harga `Rp 45.000` hingga `Rp 285.000` mudah dibandingkan sekilas di grid 2 kolom.

### Hierarchy
- **Headline Small** (`600`, `24px`, `32px`): Judul Top App Bar utama (`Katalog Preloved`) dan harga sorotan di Detail Barang.
- **Title Medium** (`600`, `16px`, `22px`): Judul Modal Bottom Sheet (`Filter Rentang Harga`), judul form, dan harga kartu utama.
- **Title Small** (`600`, `14px`, `20px`): `nama_barang` pada kartu katalog (maks 2 baris), label tombol utama/outlined.
- **Body Medium** (`400`, `14px`, `20px`): Nilai kolom input, keterangan kondisi fisik barang, dan copy empty state.
- **Label Medium** (`500`, `12px`, `16px`): Chip kategori, badge `Stok: 2`, label input, serta pesan error validasi.

### Named Rules
**The One-Family Operate Rule.** Gunakan satu keluarga font (`Inter` / `Roboto`) di seluruh UI; ciptakan hierarki lewat ukuran, bobot (`400`/`500`/`600`), dan warna tinta — bukan font display dekoratif pada label tombol atau form.

## Layout

- **Kanvas Ponsel Android**: `412 × 915 dp` dengan margin horizontal layar `16px`, gutter grid 2 kolom `12px` (lebar kartu `184px`), safe area status bar `44px`, dan gesture bar `24px`.
- **Ritme Spasi**: Skala 4pt (`4 / 8 / 12 / 16 / 24px`). Jarak antar elemen dalam satu kelompok `6–8px`; pemisah antar section `16–24px`.
- **Target Sentuh**: Setiap tombol, ikon AppBar, chip filter, dan shutter kamera memenuhi area sentuh minimum `48 × 48 dp` dengan celah minimal `8 dp`.

## Elevation & Depth

Sistem memakai **tonal layering + hairline border (`1px #E8E2D9`)** sebagai default yang bersih dan datar. Bayangan halus hanya dipakai pada elemen yang benar-benar mengambang di atas konten (FAB dan Modal Bottom Sheet).

### Shadow Vocabulary
- **Floating Action Shadow** (`0 6px 16px rgba(28, 27, 25, 0.16)`): Eksklusif untuk FAB `+ Tambah` di layar katalog.
- **Modal Sheet Shadow** (`0 -4px 24px rgba(28, 27, 25, 0.14)`): Eksklusif untuk Modal Bottom Sheet `Filter Rentang Harga` di atas scrim `#00000066`.

### Named Rules
**The Flat-Cards Rule.** Kartu barang tidak memakai drop shadow berat; pemisahan dari latar `#FAF8F5` dicapai lewat permukaan putih `#FFFFFF` dan border tipis `1px #E8E2D9`.

## Shapes

- **Kartu Produk (`16px`)**: Sudut lembut dengan `clip: true` sehingga foto `4:3` di bagian atas menyatu rapi dengan sudut kartu.
- **Tombol & Input Field (`12px`)**: Tegas namun ramah sentuhan untuk form operasional.
- **Chip Kategori & Badge Stok (`8px` / pill `999px`)**: Membedakan kontrol filter (`8px`) dari badge status non-interaktif (`999px`).
- **Modal Bottom Sheet (`24px` atas, `0` bawah)**: Bentuk kanonis Android Material 3.

## Components

### Buttons
- **Shape:** Sudut membulat sedang (`12px`), tinggi minimum `48px`.
- **Primary:** Latar `#2E5A44`, teks `#FFFFFF`, bobot `600`.
- **Outlined:** Latar `#FFFFFF`, border `1px #D4CEC4`, teks `#1C1B19`.
- **Destructive Outlined:** Latar `#FFFFFF`, border `1px #BA1A1A`, teks `#BA1A1A` (untuk aksi `Hapus`).
- **FAB:** Extended FAB `#2E5A44`, tinggi `56px`, radius `16px`, satu-satunya aksi primer melayang (`+ Tambah`).

### Chips
- **Default:** Latar `#F3EFE9`, teks `#5C5852`, radius `8px`.
- **Selected:** Latar `#D7EBE0`, teks `#123524`, bobot `600`, radius `8px`.

### Cards / Containers (`BarangCard`)
- **Corner Style:** `16px`, `clip: true`.
- **Background:** `#FFFFFF` dengan border `1px #E8E2D9`.
- **Internal Structure:** Foto `4:3` penuh di atas (dengan pill kategori tipis di pojok kiri atas), diikuti body padding `12px` berisi `nama_barang` (maks 2 baris), `harga` bold, dan baris bawah `Stok: X` (warna netral jika ≥ 2, warna terracotta jika tersisa 1).

### Inputs / Fields
- **Default:** Latar `#FFFFFF`, border `1px #D4CEC4`, radius `12px`, tinggi `52px`, prefix `Rp` tetap untuk input harga.
- **Error (Validasi Angka Positif):** Border `1.5px #BA1A1A`, teks helper `#BA1A1A` tepat di bawah field menyebutkan aturan spesifik (*"Harga harus berupa angka positif lebih dari 0"*).

### Active Filter Banner
- Bar ringkas di bawah chip kategori dengan latar `#D7EBE0`, teks `#123524` (`Harga: Rp50.000 – Rp150.000 · 3 barang`), dan tombol ikon `×` untuk reset sekali ketuk.

## Do's and Don'ts

### Do:
- **Do** tampilkan 4 field wajib (`nama_barang`, `harga`, `stok`, `foto_barang`) dengan jelas di alur katalog, form, dan detail.
- **Do** pakai ikon vektor dengan ketebalan stroke seragam (`1.75–2px`) di semua tombol dan AppBar.
- **Do** tampilkan pesan error validasi angka positif secara langsung di bawah field bermasalah (`harga`, `stok`, `min/max`).
- **Do** pisahkan empty state katalog kosong dan empty state filter tidak cocok beserta tombol pemulihannya (`Tambah Barang` vs `Reset Filter`).

### Don't:
- **Don't** menumpuk kartu di dalam kartu (*nested cards*) atau menambahkan eyebrow/kicker di atas judul layar.
- **Don't** memakai emoji sebagai pengganti ikon UI.
- **Don't** meniru navigasi atau komponen iOS (Cupertino switch/dialog) pada aplikasi Android ini.
- **Don't** menyembunyikan status filter rentang harga yang sedang aktif dari layar katalog.
