import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thriftstore_app/core/constants/app_constants.dart';
import 'package:thriftstore_app/features/catalog/data/models/barang_model.dart';
import 'package:thriftstore_app/features/catalog/data/models/price_range_filter.dart';
import 'package:thriftstore_app/features/catalog/data/repositories/barang_repository.dart';

class CatalogProvider extends ChangeNotifier {
  final BarangRepository _repository;

  List<BarangModel> _allItems = <BarangModel>[];
  String _selectedCategory = AppConstants.categoryAll;
  String _searchQuery = '';
  PriceRangeFilter _priceFilter = PriceRangeFilter.empty;
  bool _isLoading = false;
  bool _isMutating = false;
  String? _errorMessage;

  CatalogProvider({BarangRepository? repository})
      : _repository = repository ?? BarangRepository();

  List<BarangModel> get allItems => List.unmodifiable(_allItems);
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  PriceRangeFilter get priceFilter => _priceFilter;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;

  bool get hasActiveFilters =>
      _priceFilter.isActive ||
      _selectedCategory != AppConstants.categoryAll ||
      _searchQuery.trim().isNotEmpty;

  List<BarangModel> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _allItems.where((item) {
      if (_selectedCategory != AppConstants.categoryAll &&
          item.kategori != _selectedCategory) {
        return false;
      }
      if (!_priceFilter.matches(item.harga)) {
        return false;
      }
      if (query.isNotEmpty &&
          !item.namaBarang.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> loadBarang({bool useServerFilter = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allItems = await _repository.fetchBarang(
        kategori: useServerFilter ? _selectedCategory : AppConstants.categoryAll,
        priceFilter: useServerFilter ? _priceFilter : PriceRangeFilter.empty,
        searchQuery: useServerFilter ? _searchQuery : '',
      );
    } on PostgrestException catch (e) {
      _errorMessage = 'Gagal memuat katalog: ${e.message}';
    } catch (e) {
      _errorMessage = 'Gagal memuat katalog. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setPriceFilter(PriceRangeFilter filter) {
    if (_priceFilter == filter) return;
    _priceFilter = filter;
    notifyListeners();
  }

  void clearPriceFilter() {
    if (!_priceFilter.isActive) return;
    _priceFilter = PriceRangeFilter.empty;
    notifyListeners();
  }

  void resetAllFilters() {
    _selectedCategory = AppConstants.categoryAll;
    _searchQuery = '';
    _priceFilter = PriceRangeFilter.empty;
    notifyListeners();
  }

  Future<BarangModel> addBarang({
    required String namaBarang,
    required int harga,
    required int stok,
    required String kategori,
    String? kondisi,
    required File photoFile,
  }) async {
    _isMutating = true;
    notifyListeners();
    try {
      final created = await _repository.createBarang(
        namaBarang: namaBarang,
        harga: harga,
        stok: stok,
        kategori: kategori,
        kondisi: kondisi,
        photoFile: photoFile,
      );
      _allItems = <BarangModel>[created, ..._allItems];
      return created;
    } finally {
      _isMutating = false;
      notifyListeners();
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
    _isMutating = true;
    notifyListeners();
    try {
      final updated = await _repository.updateBarang(
        existing: existing,
        namaBarang: namaBarang,
        harga: harga,
        stok: stok,
        kategori: kategori,
        kondisi: kondisi,
        newPhotoFile: newPhotoFile,
      );
      _allItems = _allItems
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
      return updated;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> deleteBarang(BarangModel item) async {
    _isMutating = true;
    notifyListeners();
    try {
      await _repository.deleteBarang(item);
      _allItems = _allItems.where((e) => e.id != item.id).toList();
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  void clearLocalState() {
    _allItems = <BarangModel>[];
    _selectedCategory = AppConstants.categoryAll;
    _searchQuery = '';
    _priceFilter = PriceRangeFilter.empty;
    _errorMessage = null;
    notifyListeners();
  }
}
