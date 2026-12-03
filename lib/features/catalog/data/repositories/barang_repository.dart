import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thriftstore_app/core/constants/app_constants.dart';
import 'package:thriftstore_app/features/catalog/data/models/barang_model.dart';
import 'package:thriftstore_app/features/catalog/data/models/price_range_filter.dart';

class BarangRepository {
  final SupabaseClient _client;

  BarangRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  Future<List<BarangModel>> fetchBarang({
    String kategori = AppConstants.categoryAll,
    PriceRangeFilter priceFilter = PriceRangeFilter.empty,
    String searchQuery = '',
  }) async {
    var query = _client
        .from(AppConstants.tableBarang)
        .select('*, profiles(nama)');

    if (kategori != AppConstants.categoryAll) {
      query = query.eq('kategori', kategori);
    }
    if (priceFilter.minPrice != null) {
      query = query.gte('harga', priceFilter.minPrice!);
    }
    if (priceFilter.maxPrice != null) {
      query = query.lte('harga', priceFilter.maxPrice!);
    }
    final trimmedSearch = searchQuery.trim();
    if (trimmedSearch.isNotEmpty) {
      query = query.ilike('nama_barang', '%$trimmedSearch%');
    }

    final rows = await query.order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((e) => BarangModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<BarangModel> createBarang({
    required String namaBarang,
    required int harga,
    required int stok,
    required String kategori,
    String? kondisi,
    required File photoFile,
  }) async {
    _validatePositiveDomainFields(
      namaBarang: namaBarang,
      harga: harga,
      stok: stok,
    );

    if (!photoFile.existsSync()) {
      throw ArgumentError('File foto barang tidak ditemukan.');
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Sesi masuk tidak ditemukan. Silakan login ulang.');
    }

    final storagePath =
        '${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    await _client.storage.from(AppConstants.bucketFotoBarang).upload(
          storagePath,
          photoFile,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    final fotoUrl = _client.storage
        .from(AppConstants.bucketFotoBarang)
        .getPublicUrl(storagePath);

    try {
      final inserted = await _client
          .from(AppConstants.tableBarang)
          .insert({
            'seller_id': user.id,
            'nama_barang': namaBarang.trim(),
            'harga': harga,
            'stok': stok,
            'foto_barang': fotoUrl,
            'kategori': kategori,
            'kondisi': (kondisi != null && kondisi.trim().isNotEmpty)
                ? kondisi.trim()
                : null,
            'storage_path': storagePath,
          })
          .select('*, profiles(nama)')
          .single();

      return BarangModel.fromJson(inserted);
    } catch (e) {
      // Rollback: hapus file foto yang baru terunggah jika insert DB gagal
      await _safeRemoveStorageFile(storagePath);
      rethrow;
    }
  }

  Future<BarangModel> updateBarang({
    required BarangModel existing,
    required String namaBarang,
    required int harga,
    required int stok,
    required String kategori,
    String? kondisi,
    File? newPhotoFile,
  }) async {
    _validatePositiveDomainFields(
      namaBarang: namaBarang,
      harga: harga,
      stok: stok,
    );

    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Sesi masuk tidak ditemukan. Silakan login ulang.');
    }

    String fotoUrl = existing.fotoBarang;
    String? storagePath = existing.storagePath;
    String? newlyUploadedPath;

    if (newPhotoFile != null && newPhotoFile.existsSync()) {
      newlyUploadedPath =
          '${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _client.storage.from(AppConstants.bucketFotoBarang).upload(
            newlyUploadedPath,
            newPhotoFile,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: false,
            ),
          );
      fotoUrl = _client.storage
          .from(AppConstants.bucketFotoBarang)
          .getPublicUrl(newlyUploadedPath);
      storagePath = newlyUploadedPath;
    }

    try {
      final updated = await _client
          .from(AppConstants.tableBarang)
          .update({
            'nama_barang': namaBarang.trim(),
            'harga': harga,
            'stok': stok,
            'foto_barang': fotoUrl,
            'kategori': kategori,
            'kondisi': (kondisi != null && kondisi.trim().isNotEmpty)
                ? kondisi.trim()
                : null,
            'storage_path': storagePath,
          })
          .eq('id', existing.id)
          .select('*, profiles(nama)')
          .single();

      // Bersihkan foto lama jika berhasil ganti foto baru
      if (newlyUploadedPath != null &&
          existing.storagePath != null &&
          existing.storagePath!.isNotEmpty) {
        await _safeRemoveStorageFile(existing.storagePath!);
      }

      return BarangModel.fromJson(updated);
    } catch (e) {
      if (newlyUploadedPath != null) {
        await _safeRemoveStorageFile(newlyUploadedPath);
      }
      rethrow;
    }
  }

  Future<void> deleteBarang(BarangModel item) async {
    await _client.from(AppConstants.tableBarang).delete().eq('id', item.id);
    if (item.storagePath != null && item.storagePath!.isNotEmpty) {
      await _safeRemoveStorageFile(item.storagePath!);
    }
  }

  void _validatePositiveDomainFields({
    required String namaBarang,
    required int harga,
    required int stok,
  }) {
    if (namaBarang.trim().isEmpty) {
      throw ArgumentError('Nama barang wajib diisi.');
    }
    if (harga <= 0) {
      throw ArgumentError('Harga harus berupa angka positif lebih dari 0.');
    }
    if (stok <= 0) {
      throw ArgumentError('Stok harus berupa angka positif lebih dari 0.');
    }
  }

  Future<void> _safeRemoveStorageFile(String path) async {
    try {
      await _client.storage.from(AppConstants.bucketFotoBarang).remove([path]);
    } catch (_) {
      // Abaikan jika file sudah terhapus sebelumnya
    }
  }
}
