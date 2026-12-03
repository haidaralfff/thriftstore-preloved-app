import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thriftstore_app/core/constants/app_constants.dart';
import 'package:thriftstore_app/core/theme/app_theme.dart';
import 'package:thriftstore_app/core/widgets/empty_state_widget.dart';
import 'package:thriftstore_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:thriftstore_app/features/catalog/data/models/barang_model.dart';
import 'package:thriftstore_app/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:thriftstore_app/features/catalog/presentation/screens/barang_detail_screen.dart';
import 'package:thriftstore_app/features/catalog/presentation/widgets/barang_card.dart';
import 'package:thriftstore_app/features/catalog/presentation/widgets/price_range_filter_sheet.dart';
import 'package:thriftstore_app/features/item_form/presentation/screens/barang_form_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogProvider>().loadBarang();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openPriceFilter() async {
    final catalog = context.read<CatalogProvider>();
    final result = await PriceRangeFilterSheet.show(
      context,
      initialFilter: catalog.priceFilter,
    );
    if (result != null && mounted) {
      catalog.setPriceFilter(result);
    }
  }

  Future<void> _openAddBarang() async {
    await Navigator.of(context).push<BarangModel?>(
      MaterialPageRoute<BarangModel?>(
        builder: (_) => const BarangFormScreen(),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final profile = context.read<AuthProvider>().profile;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: const Text('Keluar dari Akun?'),
        content: Text(
          'Anda sedang masuk sebagai ${profile?.nama ?? 'Pengguna'} (${profile?.role.label ?? ''}).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<CatalogProvider>().clearLocalState();
      await context.read<AuthProvider>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();
    final catalog = context.watch<CatalogProvider>();
    final items = catalog.filteredItems;
    final isPenjual = auth.isPenjual;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Text(AppConstants.appName),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isPenjual
                    ? AppColors.primaryContainer
                    : AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isPenjual
                      ? AppColors.primary.withValues(alpha: 0.25)
                      : AppColors.surfaceContainerHigh,
                ),
              ),
              child: Text(
                isPenjual ? 'Penjual' : 'Pembeli',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isPenjual
                      ? AppColors.onPrimaryContainer
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _confirmLogout,
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Search Bar + Filter Rentang Harga Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: catalog.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Cari pakaian, sepatu, aksesoris...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: catalog.searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                catalog.setSearchQuery('');
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: catalog.priceFilter.isActive
                          ? AppColors.primary
                          : AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: _openPriceFilter,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: catalog.priceFilter.isActive
                                  ? AppColors.primary
                                  : AppColors.outlineVariant,
                            ),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: catalog.priceFilter.isActive
                                ? AppColors.onPrimary
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    if (catalog.priceFilter.isActive)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Category Chips (Semua, Pakaian, Sepatu, Aksesoris)
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.filterCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final category = AppConstants.filterCategories[index];
                final selected = catalog.selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primaryContainer,
                  backgroundColor: AppColors.surfaceContainerLow,
                  side: BorderSide(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.3)
                        : Colors.transparent,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.onPrimaryContainer
                        : AppColors.onSurfaceVariant,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onSelected: (_) => catalog.setCategory(category),
                );
              },
            ),
          ),

          // Active Price Filter Banner (06_Katalog_Terfilter)
          if (catalog.priceFilter.isActive) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.filter_alt_outlined,
                      size: 16,
                      color: AppColors.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Harga: ${catalog.priceFilter.formatSummary()} · ${items.length} barang',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: catalog.clearPriceFilter,
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Hapus filter harga',
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),

          // Main Catalog Content
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => catalog.loadBarang(),
              child: _buildCatalogBody(
                context,
                catalog: catalog,
                items: items,
                isPenjual: isPenjual,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: isPenjual
          ? FloatingActionButton.extended(
              onPressed: _openAddBarang,
              icon: const Icon(Icons.add_a_photo_outlined, size: 20),
              label: const Text(
                'Tambah',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  Widget _buildCatalogBody(
    BuildContext context, {
    required CatalogProvider catalog,
    required List<BarangModel> items,
    required bool isPenjual,
  }) {
    if (catalog.isLoading && catalog.allItems.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (catalog.errorMessage != null && catalog.allItems.isEmpty) {
      return ListView(
        children: [
          EmptyStateWidget(
            icon: Icons.wifi_off_rounded,
            title: 'Katalog Belum Dapat Dimuat',
            subtitle: catalog.errorMessage!,
            actionLabel: 'Coba Lagi',
            onAction: () => catalog.loadBarang(),
          ),
        ],
      );
    }

    if (items.isEmpty) {
      // Bedakan 2 Empty State: Filter tidak cocok vs Katalog kosong
      if (catalog.hasActiveFilters) {
        final rangeText = catalog.priceFilter.isActive
            ? 'pada rentang harga ${catalog.priceFilter.formatSummary()}'
            : 'sesuai pencarian dan kategori yang dipilih';
        return ListView(
          children: [
            EmptyStateWidget(
              icon: Icons.search_off_rounded,
              title: 'Tidak Ada Barang Ditemukan',
              subtitle: 'Tidak ada barang preloved $rangeText.',
              actionLabel: 'Reset Filter',
              onAction: () {
                _searchController.clear();
                catalog.resetAllFilters();
              },
            ),
          ],
        );
      }

      return ListView(
        children: [
          EmptyStateWidget(
            icon: Icons.checkroom_outlined,
            title: 'Belum Ada Barang Preloved',
            subtitle: isPenjual
                ? 'Mulai potret kondisi fisik pakaian, sepatu, atau aksesoris pertamamu langsung dari kamera HP.'
                : 'Penjual belum mengunggah katalog barang bekas saat ini. Tarik ke bawah untuk menyegarkan.',
            actionLabel: isPenjual ? 'Tambah Barang' : 'Muat Ulang',
            onAction: isPenjual ? _openAddBarang : () => catalog.loadBarang(),
          ),
        ],
      );
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16, 4, 16, isPenjual ? 88 : 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.70,
      ),
      itemCount: items.length,
      itemBuilder: (_, index) {
        final barang = items[index];
        return BarangCard(
          barang: barang,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BarangDetailScreen(barang: barang),
              ),
            );
          },
        );
      },
    );
  }
}
