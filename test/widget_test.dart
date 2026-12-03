import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriftstore_app/core/theme/app_theme.dart';
import 'package:thriftstore_app/features/catalog/data/models/price_range_filter.dart';
import 'package:thriftstore_app/features/catalog/presentation/widgets/price_range_filter_sheet.dart';

void main() {
  testWidgets('PriceRangeFilterSheet menolak min > max dan menerapkan rentang valid', (
    WidgetTester tester,
  ) async {
    PriceRangeFilter? applied;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () async {
                  applied = await PriceRangeFilterSheet.show(
                    context,
                    initialFilter: PriceRangeFilter.empty,
                  );
                },
                child: const Text('Buka Filter'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Filter'));
    await tester.pumpAndSettle();

    final textFields = find.byType(TextFormField);
    expect(textFields, findsNWidgets(2));

    // Uji min > max -> harus menampilkan pesan error
    await tester.enterText(textFields.at(0), '200000');
    await tester.enterText(textFields.at(1), '100000');
    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();

    expect(
      find.text('Harga minimum tidak boleh lebih besar dari harga maksimum'),
      findsOneWidget,
    );
    expect(applied, isNull);

    // Uji rentang valid -> sheet menutup & mengembalikan PriceRangeFilter
    await tester.enterText(textFields.at(0), '50000');
    await tester.enterText(textFields.at(1), '150000');
    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();

    expect(applied, equals(const PriceRangeFilter(minPrice: 50000, maxPrice: 150000)));
  });
}
