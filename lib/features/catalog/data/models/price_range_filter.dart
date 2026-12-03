import 'package:thriftstore_app/core/utils/currency_formatter.dart';

class PriceRangeFilter {
  final int? minPrice;
  final int? maxPrice;

  const PriceRangeFilter({this.minPrice, this.maxPrice});

  static const PriceRangeFilter empty = PriceRangeFilter();

  bool get isActive => minPrice != null || maxPrice != null;

  bool matches(int harga) {
    if (minPrice != null && harga < minPrice!) return false;
    if (maxPrice != null && harga > maxPrice!) return false;
    return true;
  }

  String formatSummary() {
    if (minPrice != null && maxPrice != null) {
      return '${CurrencyFormatter.formatRupiah(minPrice!)} – ${CurrencyFormatter.formatRupiah(maxPrice!)}';
    }
    if (minPrice != null) {
      return '≥ ${CurrencyFormatter.formatRupiah(minPrice!)}';
    }
    if (maxPrice != null) {
      return '≤ ${CurrencyFormatter.formatRupiah(maxPrice!)}';
    }
    return 'Semua Harga';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceRangeFilter &&
          minPrice == other.minPrice &&
          maxPrice == other.maxPrice;

  @override
  int get hashCode => Object.hash(minPrice, maxPrice);
}
