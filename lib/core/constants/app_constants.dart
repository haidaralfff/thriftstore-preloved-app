class AppConstants {
  AppConstants._();

  static const String appName = 'ThriftStore';
  static const String appTagline = 'Katalog Barang Preloved Terkurasi';

  static const String tableBarang = 'barang';
  static const String tableProfiles = 'profiles';
  static const String bucketFotoBarang = 'foto-barang';

  static const String categoryAll = 'Semua';
  static const List<String> itemCategories = <String>[
    'Pakaian',
    'Sepatu',
    'Aksesoris',
  ];
  static const List<String> filterCategories = <String>[
    categoryAll,
    ...itemCategories,
  ];

  static const List<String> conditionPresets = <String>[
    'Seperti Baru',
    'Layak Pakai',
    'Ada Minus Ringan',
  ];

  static const int maxUploadBytes = 3 * 1024 * 1024; // 3 MB
}
