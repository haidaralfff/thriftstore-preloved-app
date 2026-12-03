class PositiveNumberValidator {
  PositiveNumberValidator._();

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

  /// Validasi konsistensi rentang harga: min > 0, max > 0, dan min <= max.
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
