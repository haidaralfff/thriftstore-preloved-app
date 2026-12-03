import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:thriftstore_app/core/theme/app_theme.dart';

class PhotoPreviewScreen extends StatefulWidget {
  final File capturedFile;

  const PhotoPreviewScreen({
    super.key,
    required this.capturedFile,
  });

  @override
  State<PhotoPreviewScreen> createState() => _PhotoPreviewScreenState();
}

class _PhotoPreviewScreenState extends State<PhotoPreviewScreen> {
  bool _isCompressing = false;

  Future<File> _compressCapturedPhoto(File sourceFile) async {
    final tempDir = await getTemporaryDirectory();
    final targetPath = p.join(
      tempDir.path,
      'thrift_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    final compressed = await FlutterImageCompress.compressAndGetFile(
      sourceFile.absolute.path,
      targetPath,
      quality: 80,
      minWidth: 1080,
      minHeight: 1080,
      format: CompressFormat.jpeg,
      autoCorrectionAngle: true,
    );

    if (compressed != null) {
      // Hapus raw file sementara agar hemat ruang penyimpanan
      try {
        if (sourceFile.existsSync()) {
          await sourceFile.delete();
        }
      } catch (_) {}
      return File(compressed.path);
    }
    return sourceFile;
  }

  Future<void> _usePhoto() async {
    if (_isCompressing) return;
    setState(() => _isCompressing = true);
    try {
      final optimized = await _compressCapturedPhoto(widget.capturedFile);
      if (!mounted) return;
      Navigator.of(context).pop<File>(optimized);
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context).pop<File>(widget.capturedFile);
    }
  }

  Future<void> _retakePhoto() async {
    if (_isCompressing) return;
    try {
      if (widget.capturedFile.existsSync()) {
        await widget.capturedFile.delete();
      }
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pop<File?>(null);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.cameraScrim,
      appBar: AppBar(
        backgroundColor: AppColors.cameraScrim,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: _retakePhoto,
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Ulangi Foto',
        ),
        title: const Text(
          'Pratinjau Kondisi Barang',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      widget.capturedFile,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: const BoxDecoration(
                color: Color(0xFF1A1B18),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Pastikan detail kain, jahitan, atau minus fisik barang terlihat jelas.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFD5D1C8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isCompressing ? null : _retakePhoto,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xFF6B6760),
                              width: 1,
                            ),
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Ulangi Foto'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isCompressing ? null : _usePhoto,
                          icon: _isCompressing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 18),
                          label: Text(
                            _isCompressing ? 'Memproses...' : 'Gunakan Foto',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
