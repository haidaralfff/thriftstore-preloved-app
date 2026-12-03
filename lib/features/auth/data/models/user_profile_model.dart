enum UserRole {
  pembeli,
  penjual;

  String get value => name;

  String get label => this == UserRole.penjual ? 'Penjual' : 'Pembeli';

  static UserRole fromString(String? raw) {
    return raw == 'penjual' ? UserRole.penjual : UserRole.pembeli;
  }
}

class UserProfileModel {
  final String id;
  final String nama;
  final String email;
  final UserRole role;
  final DateTime? createdAt;

  const UserProfileModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.createdAt,
  });

  bool get isPenjual => role == UserRole.penjual;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      nama: (json['nama'] as String? ?? '').trim(),
      email: json['email'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String?),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
