class BarangModel {
  final String id;
  final String sellerId;
  final String? sellerNama;
  final String namaBarang;
  final int harga;
  final int stok;
  final String fotoBarang;
  final String kategori;
  final String? kondisi;
  final String? storagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BarangModel({
    required this.id,
    required this.sellerId,
    this.sellerNama,
    required this.namaBarang,
    required this.harga,
    required this.stok,
    required this.fotoBarang,
    this.kategori = 'Pakaian',
    this.kondisi,
    this.storagePath,
    this.createdAt,
    this.updatedAt,
  });

  factory BarangModel.fromJson(Map<String, dynamic> json) {
    String? sellerNama;
    final profilesJoin = json['profiles'];
    if (profilesJoin is Map<String, dynamic>) {
      sellerNama = (profilesJoin['nama'] as String?)?.trim();
    }

    return BarangModel(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String? ?? '',
      sellerNama: sellerNama,
      namaBarang: (json['nama_barang'] as String? ?? '').trim(),
      harga: (json['harga'] as num?)?.toInt() ?? 0,
      stok: (json['stok'] as num?)?.toInt() ?? 0,
      fotoBarang: json['foto_barang'] as String? ?? '',
      kategori: json['kategori'] as String? ?? 'Pakaian',
      kondisi: (json['kondisi'] as String?)?.trim(),
      storagePath: json['storage_path'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toPayload({bool includeSellerId = false}) {
    final trimmedKondisi = kondisi?.trim();
    return <String, dynamic>{
      if (includeSellerId) 'seller_id': sellerId,
      'nama_barang': namaBarang.trim(),
      'harga': harga,
      'stok': stok,
      'foto_barang': fotoBarang,
      'kategori': kategori,
      'kondisi': (trimmedKondisi != null && trimmedKondisi.isNotEmpty)
          ? trimmedKondisi
          : null,
      if (storagePath != null) 'storage_path': storagePath,
    };
  }

  BarangModel copyWith({
    String? id,
    String? sellerId,
    String? sellerNama,
    String? namaBarang,
    int? harga,
    int? stok,
    String? fotoBarang,
    String? kategori,
    String? kondisi,
    String? storagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BarangModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      sellerNama: sellerNama ?? this.sellerNama,
      namaBarang: namaBarang ?? this.namaBarang,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      fotoBarang: fotoBarang ?? this.fotoBarang,
      kategori: kategori ?? this.kategori,
      kondisi: kondisi ?? this.kondisi,
      storagePath: storagePath ?? this.storagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
