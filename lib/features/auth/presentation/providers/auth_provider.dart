import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thriftstore_app/features/auth/data/models/user_profile_model.dart';
import 'package:thriftstore_app/features/auth/data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  StreamSubscription<AuthState>? _authSub;

  UserProfileModel? _profile;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository() {
    _bootstrap();
  }

  UserProfileModel? get profile => _profile;
  bool get isAuthenticated => _profile != null;
  bool get isPenjual => _profile?.isPenjual ?? false;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> _bootstrap() async {
    try {
      _profile = await _repository.fetchCurrentProfile();
    } catch (_) {
      _profile = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }

    _authSub = _repository.authStateChanges.listen((state) async {
      if (state.event == AuthChangeEvent.signedOut) {
        _profile = null;
        notifyListeners();
      } else if (state.event == AuthChangeEvent.signedIn && _profile == null) {
        try {
          _profile = await _repository.fetchCurrentProfile();
          notifyListeners();
        } catch (_) {}
      }
    });
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.signIn(email: email, password: password);
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      return false;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat masuk: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String nama,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.signUp(
        nama: nama,
        email: email,
        password: password,
        role: role,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal membuat akun: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await _repository.signOut();
      _profile = null;
      _errorMessage = null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String _mapAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah. Silakan periksa kembali.';
    }
    if (lower.contains('already registered') || lower.contains('user already exists')) {
      return 'Email ini sudah terdaftar. Silakan masuk dengan akun Anda.';
    }
    if (lower.contains('password should be at least')) {
      return 'Kata sandi minimal 6 karakter.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek email Anda atau matikan Confirm Email di Supabase.';
    }
    return raw;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
