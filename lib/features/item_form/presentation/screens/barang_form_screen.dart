import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thriftstore_app/core/constants/app_constants.dart';
import 'package:thriftstore_app/core/theme/app_theme.dart';
import 'package:thriftstore_app/core/utils/positive_number_validator.dart';
import 'package:thriftstore_app/features/camera/presentation/screens/realtime_camera_screen.dart';
import 'package:thriftstore_app/features/catalog/data/models/barang_model.dart';
import 'package:thriftstore_app/features/catalog/presentation/providers/catalog_provider.dart';

class BarangFormScreen extends StatefulWidget {
  final BarangModel? existingBarang;

  const BarangFormScreen({
    super.key,
    this.existingBarang,
  });

  bool get isEditMode => existingBarang != null;

  @override
  State<BarangFormScreen> createState() => _BarangFormScreenState();
}

class _BarangFormScreenState extends State<BarangFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _hargaController;
  late final TextEditingController _stokController;
  late final TextEditingController _kondisiController;

  late String _selectedCategory;
  File? _capturedPhoto;
  String? _photoError;
  bool _hasAttemptedSubmit = false;

  @override
  void initState() {
    super.initState();
    final item = widget.existingBarang;
    _namaController = TextEditingController(text: item?.namaBarang ?? '');
    _hargaController = TextEditingController(
      text: item != null ? item.harga.toString() : '',
    );
    _stokController = TextEditingController(
      text: item != null ? item.stok.toString() : '',
    );
    _kondisiController = TextEditingController(text: item?.kondisi ?? '');
    _selectedCategory = item?.kategori ?? AppConstants.itemCategories.first;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _kondisiController.dispose();
    super.dispose();
  }

  Future<void> _openRealtimeCamera() async {
    final File? photo = await Navigator.of(context).push<File?>(
      MaterialPageRoute<File?>(
        builder: (_) => const RealtimeCameraScreen(),
      ),
    );
    if (photo != null && mounted) {
      setState(() {
        _capturedPhoto = photo;
        _photoError = null;
      });
    }
  }

  bool get _hasValidPhoto =>
      _capturedPhoto != null ||
      (widget.isEditMode && widget.existingBarang!.fotoBarang.isNotEmpty);

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _hasAttemptedSubmit = true;
      _photoError = _hasValidPhoto
          ? null
          : 'Foto kondisi fisik barang wajib dipotret dari kamera HP';
    });

    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || !_hasValidPhoto) return;

    final nama = _namaController.text.trim();
    final harga = int.parse(_hargaController.text.trim());
    final stok = int.parse(_stokController.text.trim());
    final kondisi = _kondisiController.text.trim();

    final catalog = context.read<CatalogProvider>();

    try {
      if (widget.isEditMode) {
        final updated = await catalog.updateBarang(
          existing: widget.existingBarang!,
          namaBarang: nama,
          harga: harga,
          stok: stok,
          kategori: _selectedCategory,
          kondisi: kondisi,
          newPhotoFile: _capturedPhoto,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perubahan barang berhasil disimpan.')),
        );
        Navigator.of(context).pop<BarangModel>(updated);
      } else {
        final created = await catalog.addBarang(
          namaBarang: nama,
          harga: harga,
          stok: stok,
          kategori: _selectedCategory,
          kondisi: kondisi,
          photoFile: _capturedPhoto!,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barang berhasil ditambahkan ke katalog.')),
        );
        Navigator.of(context).pop<BarangModel>(created);
      }
    } on StorageException catch (e) {
      if (!mounted) return;
      _showError('Gagal mengunggah foto ke Supabase Storage: ${e.message}');
    } on PostgrestException catch (e) {
      if (!mounted) return;
      _showError('Gagal menyimpan data ke database: ${e.message}');
    } catch (e) {
      if (!mounted) return;
      _showError('Terjadi kesalahan: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.error,
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isMutating = context.watch<CatalogProvider>().isMutating;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Edit Barang' : 'Tambah Barang'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Form(
            key: _formKey,
            autovalidateMode: _hasAttemptedSubmit
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Foto Kondisi Fisik Real-Time (foto_barang)
                Text('Foto Kondisi Fisik (Kamera Real-Time)', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                _buildPhotoPickerCard(textTheme),
                if (_photoError != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 16,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _photoError!,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),

                // 2. Nama Barang (nama_barang)
                Text('Nama Barang', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _namaController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: "Contoh: Jaket Denim Levi's Vintage M",
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Nama barang wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // 3. Kategori (Pakaian, Sepatu, Aksesoris)
                Text('Kategori', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.itemCategories.map((category) {
                    final selected = _selectedCategory == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primaryContainer,
                      backgroundColor: AppColors.surfaceContainerLow,
                      side: BorderSide(
                        color: selected
                            ? AppColors.primary
                            : AppColors.surfaceContainerHigh,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected
                            ? AppColors.onPrimaryContainer
                            : AppColors.onSurfaceVariant,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // 4. Harga & Stok (validasi angka positif ketat > 0)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Harga (Rp)', style: textTheme.titleSmall),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _hargaController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              prefixText: 'Rp ',
                              hintText: '145000',
                            ),
                            validator: (val) =>
                                PositiveNumberValidator.validateRequiredPositiveInt(
                              val,
                              fieldLabel: 'Harga',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Stok', style: textTheme.titleSmall),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _stokController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              hintText: '1',
                            ),
                            validator: (val) =>
                                PositiveNumberValidator.validateRequiredPositiveInt(
                              val,
                              fieldLabel: 'Stok',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 5. Catatan Kondisi Fisik (Opsional)
                Text('Kondisi Fisik (Opsional)', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: AppConstants.conditionPresets.map((preset) {
                    return ActionChip(
                      label: Text(preset),
                      backgroundColor: AppColors.surfaceContainerLow,
                      side: const BorderSide(color: AppColors.surfaceContainerHigh),
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                      onPressed: () {
                        setState(() => _kondisiController.text = preset);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _kondisiController,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText:
                        'Contoh: 9/10 warna masih pekat, tidak ada sobek atau noda.',
                  ),
                ),
                const SizedBox(height: 28),

                FilledButton.icon(
                  onPressed: isMutating ? null : _submit,
                  icon: isMutating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.save_outlined, size: 20),
                  label: Text(
                    isMutating
                        ? 'Menyimpan...'
                        : (widget.isEditMode
                            ? 'Simpan Perubahan'
                            : 'Simpan Barang'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPickerCard(TextTheme textTheme) {
    final hasError = _photoError != null;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasError ? AppColors.error : AppColors.outlineVariant,
          width: hasError ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: _buildPhotoPreview(textTheme),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton.icon(
              onPressed: _openRealtimeCamera,
              icon: const Icon(Icons.photo_camera_outlined, size: 20),
              label: Text(
                _hasValidPhoto ? 'Potret Ulang dari Kamera' : 'Ambil Foto Kamera',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoPreview(TextTheme textTheme) {
    if (_capturedPhoto != null) {
      return Image.file(_capturedPhoto!, fit: BoxFit.cover);
    }
    if (widget.isEditMode && widget.existingBarang!.fotoBarang.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: widget.existingBarang!.fotoBarang,
        fit: BoxFit.cover,
        placeholder: (_, _) => const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        errorWidget: (_, _, _) => const Center(
          child: Icon(Icons.broken_image_outlined, size: 36),
        ),
      );
    }
    return Container(
      color: AppColors.surfaceContainerLow,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.camera_alt_outlined,
            size: 38,
            color: AppColors.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada foto kondisi barang',
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Gunakan kamera langsung agar kondisi fisik akurat',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
