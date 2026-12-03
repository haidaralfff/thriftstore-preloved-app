import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:thriftstore_app/core/theme/app_theme.dart';
import 'package:thriftstore_app/core/utils/currency_formatter.dart';
import 'package:thriftstore_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:thriftstore_app/features/catalog/data/models/barang_model.dart';
import 'package:thriftstore_app/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:thriftstore_app/features/item_form/presentation/screens/barang_form_screen.dart';

class BarangDetailScreen extends StatefulWidget {
  final BarangModel barang;

  const BarangDetailScreen({
    super.key,
    required this.barang,
  });

  @override
  State<BarangDetailScreen> createState() => _BarangDetailScreenState();
}

class _BarangDetailScreenState extends State<BarangDetailScreen> {
  late BarangModel _barang;

  @override
  void initState() {
    super.initState();
    _barang = widget.barang;
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.of(context).push<BarangModel?>(
      MaterialPageRoute<BarangModel?>(
        builder: (_) => BarangFormScreen(existingBarang: _barang),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _barang = updated);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: const Text('Hapus Barang?'),
        content: Text(
          'Barang "${_barang.namaBarang}" beserta fotonya akan dihapus permanen dari katalog.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<CatalogProvider>().deleteBarang(_barang);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barang berhasil dihapus.')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text('Gagal menghapus barang: $e'),
        ),
      );
    }
  }

  void _showBuyerInterestSheet() {
    final sellerName = _barang.sellerNama?.isNotEmpty == true
        ? _barang.sellerNama!
        : 'Penjual ThriftStore';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Info Pemesanan Preloved',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Barang "${_barang.namaBarang}" (${CurrencyFormatter.formatRupiah(_barang.harga)}) '
              'dikelola oleh $sellerName dengan sisa stok ${_barang.stok} unit.',
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tunjukkan layar detail barang ini ke kasir/penjual "$sellerName" untuk pengecekan langsung.',
                      style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();
    final isMutating = context.watch<CatalogProvider>().isMutating;
    final isOwnerPenjual =
        auth.isPenjual && auth.profile?.id == _barang.sellerId;
    final isLowStock = _barang.stok <= 1;

    final createdLabel = _barang.createdAt != null
        ? DateFormat('d MMM yyyy, HH:mm').format(_barang.createdAt!.toLocal())
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: CachedNetworkImage(
                imageUrl: _barang.fotoBarang,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  color: AppColors.surfaceContainerLow,
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.surfaceContainerLow,
                  child: const Icon(
                    Icons.broken_image_outlined,
                    size: 48,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _barang.kategori,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isLowStock
                              ? AppColors.secondaryContainer
                              : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Stok: ${_barang.stok}',
                          style: textTheme.labelMedium?.copyWith(
                            color: isLowStock
                                ? AppColors.onSecondaryContainer
                                : AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.photo_camera_outlined,
                              size: 13,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Foto Kamera Asli',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(_barang.namaBarang, style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.formatRupiah(_barang.harga),
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.surfaceContainerHigh),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kondisi Fisik Barang', style: textTheme.titleSmall),
                        const SizedBox(height: 6),
                        Text(
                          (_barang.kondisi != null &&
                                  _barang.kondisi!.trim().isNotEmpty)
                              ? _barang.kondisi!
                              : 'Barang bekas layak pakai. Foto diambil langsung dari kamera HP penjual untuk menampilkan kondisi fisik nyata.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.surfaceContainerHigh),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.storefront_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _barang.sellerNama?.isNotEmpty == true
                                    ? _barang.sellerNama!
                                    : 'Toko UMKM Preloved',
                                style: textTheme.titleSmall,
                              ),
                              if (createdLabel != null)
                                Text(
                                  'Dipotret & diunggah $createdLabel',
                                  style: textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            border: Border(
              top: BorderSide(color: AppColors.surfaceContainerHigh),
            ),
          ),
          child: isOwnerPenjual
              ? Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isMutating ? null : _confirmDelete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                        ),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text('Hapus'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: isMutating ? null : _openEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Barang'),
                      ),
                    ),
                  ],
                )
              : FilledButton.icon(
                  onPressed: _showBuyerInterestSheet,
                  icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                  label: Text('Minat Barang Ini (Stok: ${_barang.stok})'),
                ),
        ),
      ),
    );
  }
}
