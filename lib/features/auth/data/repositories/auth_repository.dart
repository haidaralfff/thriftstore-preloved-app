import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thriftstore_app/core/constants/app_constants.dart';
import 'package:thriftstore_app/features/auth/data/models/user_profile_model.dart';

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<UserProfileModel?> fetchCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final data = await _client
        .from(AppConstants.tableProfiles)
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data != null) {
      return UserProfileModel.fromJson(data);
    }

    // Fallback jika baris profile belum terbentuk (mis. user lama)
    final meta = user.userMetadata ?? <String, dynamic>{};
    final fallbackNama = (meta['nama'] as String?)?.trim();
    final nama = (fallbackNama != null && fallbackNama.isNotEmpty)
        ? fallbackNama
        : (user.email ?? 'Pengguna').split('@').first;
    final role = UserRole.fromString(meta['role'] as String?);

    final inserted = await _client
        .from(AppConstants.tableProfiles)
        .upsert({
          'id': user.id,
          'nama': nama,
          'email': user.email ?? '',
          'role': role.value,
        })
        .select()
        .single();

    return UserProfileModel.fromJson(inserted);
  }

  Future<UserProfileModel> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    if (response.user == null) {
      throw const AuthException('Gagal masuk. Periksa email dan kata sandi Anda.');
    }

    final profile = await fetchCurrentProfile();
    if (profile == null) {
      throw const AuthException('Profil pengguna tidak ditemukan.');
    }
    return profile;
  }

  Future<UserProfileModel> signUp({
    required String nama,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: <String, dynamic>{
        'nama': nama.trim(),
        'role': role.value,
      },
    );

    if (response.user == null) {
      throw const AuthException('Pendaftaran gagal. Silakan coba lagi.');
    }

    if (response.session == null) {
      throw const AuthException(
        'Akun berhasil dibuat, namun butuh konfirmasi email. '
        'Cek kotak masuk email Anda atau matikan "Confirm email" di Supabase.',
      );
    }

    final profile = await fetchCurrentProfile();
    if (profile == null) {
      throw const AuthException('Gagal memuat profil setelah pendaftaran.');
    }
    return profile;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
