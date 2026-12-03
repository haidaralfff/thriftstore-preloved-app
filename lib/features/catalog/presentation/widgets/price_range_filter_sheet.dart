import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:thriftstore_app/core/theme/app_theme.dart';
import 'package:thriftstore_app/core/utils/positive_number_validator.dart';
import 'package:thriftstore_app/features/catalog/data/models/price_range_filter.dart';

class PriceRangeFilterSheet extends StatefulWidget {
  final PriceRangeFilter initialFilter;

  const PriceRangeFilterSheet({
    super.key,
    required this.initialFilter,
  });

  static Future<PriceRangeFilter?> show(
    BuildContext context, {
    required PriceRangeFilter initialFilter,
  }) {
    return showModalBottomSheet<PriceRangeFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PriceRangeFilterSheet(initialFilter: initialFilter),
    );
  }

  @override
  State<PriceRangeFilterSheet> createState() => _PriceRangeFilterSheetState();
}

class _PriceRangeFilterSheetState extends State<PriceRangeFilterSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  String? _rangeError;

  @override
  void initState() {
    super.initState();
    _minController = TextEditingController(
      text: widget.initialFilter.minPrice?.toString() ?? '',
    );
    _maxController = TextEditingController(
      text: widget.initialFilter.maxPrice?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _applyPreset({int? minPrice, int? maxPrice}) {
    setState(() {
      _minController.text = minPrice?.toString() ?? '';
      _maxController.text = maxPrice?.toString() ?? '';
      _rangeError = null;
    });
  }

  void _reset() {
    Navigator.of(context).pop(PriceRangeFilter.empty);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _rangeError = null);

    if (!_formKey.currentState!.validate()) return;

    final rawMin = _minController.text.trim();
    final rawMax = _maxController.text.trim();
    final minPrice = rawMin.isEmpty ? null : int.tryParse(rawMin);
    final maxPrice = rawMax.isEmpty ? null : int.tryParse(rawMax);

    final rangeErr = PositiveNumberValidator.validatePriceRange(
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
    if (rangeErr != null) {
      setState(() => _rangeError = rangeErr);
      return;
    }

    Navigator.of(context).pop(
      PriceRangeFilter(minPrice: minPrice, maxPrice: maxPrice),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Filter Rentang Harga', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Masukkan batas harga minimum dan/atau maksimum dalam Rupiah (angka positif > 0).',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Harga Minimum', style: textTheme.titleSmall),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _minController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) {
                          if (_rangeError != null) {
                            setState(() => _rangeError = null);
                          }
                        },
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '50000',
                        ),
                        validator: (val) => PositiveNumberValidator
                            .validateOptionalPositivePrice(
                          val,
                          fieldLabel: 'Harga minimum',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Harga Maksimum', style: textTheme.titleSmall),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _maxController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onFieldSubmitted: (_) => _submit(),
                        onChanged: (_) {
                          if (_rangeError != null) {
                            setState(() => _rangeError = null);
                          }
                        },
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '150000',
                        ),
                        validator: (val) => PositiveNumberValidator
                            .validateOptionalPositivePrice(
                          val,
                          fieldLabel: 'Harga maksimum',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_rangeError != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _rangeError!,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text('Preset Cepat', style: textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PresetChip(
                  label: '≤ Rp50rb',
                  onTap: () => _applyPreset(maxPrice: 50000),
                ),
                _PresetChip(
                  label: 'Rp50rb – 150rb',
                  onTap: () => _applyPreset(minPrice: 50000, maxPrice: 150000),
                ),
                _PresetChip(
                  label: '≥ Rp150rb',
                  onTap: () => _applyPreset(minPrice: 150000),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Terapkan Filter'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: AppColors.surfaceContainerLow,
      side: const BorderSide(color: AppColors.surfaceContainerHigh),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurface,
      ),
    );
  }
}
