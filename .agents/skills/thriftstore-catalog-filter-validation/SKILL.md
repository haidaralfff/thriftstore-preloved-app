---
name: thriftstore-catalog-filter-validation
description: Implementasi katalog barang bekas, filter rentang harga, validasi angka positif ketat, dan unit test untuk aplikasi ThriftStore / PreLovedApp. Gunakan skill ini saat membangun form validasi harga dan stok, fitur filter rentang harga min-max, layar daftar katalog preloved, atau menulis pengujian validasi dan filter.
---

# ThriftStore / PreLovedApp — Katalog, Filter Rentang Harga & Validasi Angka Positif

Skill ini memastikan dua kriteria logika inti **ThriftStore / PreLovedApp** berjalan ketat, akurat, dan bebas bug: **validasi angka positif** dan **filter rentang harga**.

## 1. Validasi Angka Positif (3 Lapisan Perlindungan)

Jangan hanya mengandalkan keyboard angka. Terapkan validasi di 3 lapisan untuk `harga`, `stok`, dan input filter rentang harga:

### Lapisan A — Pembatasan Input UI (`TextFormField`)
- `keyboardType: TextInputType.number`
- `inputFormatters: [FilteringTextInputFormatter.digitsOnly]`
  - Secara langsung memblokir karakter `-`, `+`, `.`, `,`, spasi, dan huruf.

### Lapisan B — Helper Validator Reusable (`PositiveNumberValidator`)
Buat class utilitas terpisah di `lib/core/utils/positive_number_validator.dart` agar mudah dipakai di form dan diuji lewat unit test:

```dart
class PositiveNumberValidator {
  /// Validasi angka bulat positif ketat (> 0), wajib diisi.
  /// Digunakan untuk field `harga` dan `stok`.
  static String? validateRequiredPositiveInt(
    String? rawValue, {
    required String fieldLabel,
  }) {
    final trimmed = rawValue?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldLabel wajib diisi';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return '$fieldLabel harus berupa angka bulat yang valid';
    }
    if (parsed <= 0) {
      return '$fieldLabel harus berupa angka positif lebih dari 0';
    }
    return null;
  }

  /// Validasi input opsional untuk filter rentang harga (boleh kosong,
  /// tetapi jika diisi wajib angka positif > 0).
  static String? validateOptionalPositivePrice(
    String? rawValue, {
    required String fieldLabel,
  }) {
    final trimmed = rawValue?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return '$fieldLabel harus berupa angka valid';
    }
    if (parsed <= 0) {
      return '$fieldLabel harus berupa angka positif lebih dari 0';
    }
    return null;
  }

  /// Validasi konsistensi rentang harga: min <= max.
  static String? validatePriceRange({int? minPrice, int? maxPrice}) {
    if (minPrice != null && minPrice <= 0) {
      return 'Harga minimum harus berupa angka positif lebih dari 0';
    }
    if (maxPrice != null && maxPrice <= 0) {
      return 'Harga maksimum harus berupa angka positif lebih dari 0';
    }
    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      return 'Harga minimum tidak boleh lebih besar dari harga maksimum';
    }
    return null;
  }
}
```

### Lapisan C — Penjaga Domain / Repository, Form Foto & Constraint PostgreSQL
- Sebelum menulis ke Supabase, repository tetap memvalidasi ulang `harga > 0` dan `stok > 0` (melempar `ArgumentError` jika dilanggar). Di sisi server, tabel PostgreSQL `barang` juga menegakkan `CHECK (harga > 0)` dan `CHECK (stok > 0)`.
- Pada `BarangFormScreen`, validasi juga bahwa `nama_barang` tidak kosong dan `foto_barang` sudah diambil dari kamera (tampilkan pesan jelas jika pengguna menekan Simpan sebelum memotret barang).

## 2. Filter Rentang Harga

### Model State Filter (`PriceRangeFilter`)
```dart
class PriceRangeFilter {
  final int? minPrice;
  final int? maxPrice;

  const PriceRangeFilter({this.minPrice, this.maxPrice});

  bool get isActive => minPrice != null || maxPrice != null;

  bool matches(int harga) {
    if (minPrice != null && harga < minPrice!) return false;
    if (maxPrice != null && harga > maxPrice!) return false;
    return true;
  }

  static const empty = PriceRangeFilter();
}
```

### Aturan Perilaku Filter (Inklusif & Fleksibel)
- **Hanya `minPrice` diisi**: tampilkan semua barang dengan `harga >= minPrice`.
- **Hanya `maxPrice` diisi**: tampilkan semua barang dengan `harga <= maxPrice`.
- **Keduanya diisi**: tampilkan barang dengan `minPrice <= harga <= maxPrice` (batas inklusif).
- **Keduanya kosong / Reset**: tampilkan seluruh katalog.
- **`minPrice > maxPrice`**: tampilkan pesan error validasi di sheet filter dan jangan terapkan filter yang tidak valid.
- **Angka negatif atau `0`**: ditolak oleh `PositiveNumberValidator`.

### Strategi Query Supabase PostgreSQL & Client-Side Filtering
- **Query langsung PostgreSQL (Sangat Direkomendasikan di Supabase)**:
  PostgreSQL mendukung penggabungan filter kategori + rentang harga (`>=`, `<=`) + pencarian teks (`ilike`) dalam satu query tanpa repot composite index manual:
  ```dart
  var query = supabase.from('barang').select();
  if (selectedCategory != 'Semua') {
    query = query.eq('kategori', selectedCategory);
  }
  if (minPrice != null) {
    query = query.gte('harga', minPrice);
  }
  if (maxPrice != null) {
    query = query.lte('harga', maxPrice);
  }
  if (searchQuery.trim().isNotEmpty) {
    query = query.ilike('nama_barang', '%${searchQuery.trim()}%');
  }
  final rows = await query.order('created_at', ascending: false);
  ```
- **Client-Side Filtering (`PriceRangeFilter.matches`)**: Tetap pertahankan helper `PriceRangeFilter` di `CatalogProvider` agar filtering instan saat mengetik dan mudah diuji dengan unit test tanpa bergantung pada jaringan.

### UX Komponen Filter (`PriceRangeFilterSheet`)
- Buka lewat modal bottom sheet dari tombol **Filter Harga** di AppBar/search bar katalog.
- Isi sheet:
  1. Dua input berdampingan: **Harga Minimum (Rp)** dan **Harga Maksimum (Rp)** dengan validasi angka positif.
  2. Preset rentang cepat (opsional tapi sangat membantu UX):
     - `< Rp50.000` (`max: 50000`)
     - `Rp50.000 – Rp150.000` (`min: 50000, max: 150000`)
     - `> Rp150.000` (`min: 150000`)
  3. Tombol **"Reset"** dan **"Terapkan Filter"**.
- Saat filter aktif, tampilkan **banner/chip indikator aktif** di layar katalog (contoh: `Harga: Rp50.000 – Rp150.000 (4 barang) [×]`) agar pengguna selalu tahu daftar sedang terfilter.

## 3. Tampilan Katalog & Empty State

- **Grid 2 kolom** (responsif) menampilkan `BarangCard`:
  - Foto `foto_barang` via `CachedNetworkImage` dengan placeholder loading dan fallback icon rusak.
  - `nama_barang`, `harga` terformat (`Rp 85.000`), `stok` (`Stok: 3`), dan label kategori.
- **Bedakan 2 Empty State**:
  1. Katalog benar-benar kosong: *"Belum ada barang preloved. Mulai potret dan tambahkan barang pertamamu."* + tombol **"Tambah Barang"**.
  2. Filter tidak menemukan hasil: *"Tidak ada barang pada rentang harga yang dipilih."* + tombol **"Reset Filter"**.

## 4. Unit Test Wajib (`test/`)

Selalu sertakan unit test untuk memastikan kriteria lulus verifikasi:

1. **`test/positive_number_validator_test.dart`**:
   - Menolak `""`, `"   "`, `"abc"`, `"-1"`, `"-50000"`, `"0"`, `"12.5"`.
   - Menerima `"1"`, `"25000"`, `"150000"`.
   - `validatePriceRange` menolak `min > max`, `min <= 0`, `max <= 0`, dan menerima `min == max`, `min < max`, serta parsial (`min` saja atau `max` saja).
2. **`test/price_range_filter_test.dart`**:
   - Uji dataset tiruan (mis. harga `25000`, `50000`, `100000`, `150000`, `250000`).
   - Verifikasi batas inklusif (`min: 50000, max: 150000` -> hasil tepat `50000, 100000, 150000`).
   - Verifikasi hanya `min`, hanya `max`, dan `PriceRangeFilter.empty`.

## Checklist Verifikasi Katalog, Filter & Validasi

- [ ] Input `-`, `0`, huruf, dan field kosong ditolak pada `harga` dan `stok`.
- [ ] Filter rentang harga mendukung min saja, max saja, keduanya, dan reset.
- [ ] `Harga Min > Harga Max` ditolak dengan pesan error jelas.
- [ ] Indikator filter aktif tampil di layar katalog beserta tombol reset cepat.
- [ ] Semua unit test validator dan filter berjalan hijau (`flutter test`).
