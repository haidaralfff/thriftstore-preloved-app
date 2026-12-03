import 'package:flutter_test/flutter_test.dart';
import 'package:thriftstore_app/core/utils/positive_number_validator.dart';

void main() {
  group('PositiveNumberValidator.validateRequiredPositiveInt', () {
    test('menolak string kosong, spasi, huruf, nol, negatif, dan desimal', () {
      const invalidInputs = <String?>[
        null,
        '',
        '   ',
        'abc',
        '15rb',
        '0',
        '-1',
        '-50000',
        '12.5',
      ];

      for (final raw in invalidInputs) {
        final result = PositiveNumberValidator.validateRequiredPositiveInt(
          raw,
          fieldLabel: 'Harga',
        );
        expect(
          result,
          isNotNull,
          reason: 'Seharusnya menolak input "$raw"',
        );
      }
    });

    test('menerima angka bulat positif (> 0)', () {
      const validInputs = <String>['1', '25000', '150000', ' 75000 '];

      for (final raw in validInputs) {
        final result = PositiveNumberValidator.validateRequiredPositiveInt(
          raw,
          fieldLabel: 'Stok',
        );
        expect(
          result,
          isNull,
          reason: 'Seharusnya menerima input "$raw"',
        );
      }
    });
  });

  group('PositiveNumberValidator.validateOptionalPositivePrice', () {
    test('mengizinkan kosong dan angka positif, menolak nol/negatif/huruf', () {
      expect(
        PositiveNumberValidator.validateOptionalPositivePrice(
          '',
          fieldLabel: 'Harga minimum',
        ),
        isNull,
      );
      expect(
        PositiveNumberValidator.validateOptionalPositivePrice(
          '50000',
          fieldLabel: 'Harga minimum',
        ),
        isNull,
      );
      expect(
        PositiveNumberValidator.validateOptionalPositivePrice(
          '0',
          fieldLabel: 'Harga minimum',
        ),
        isNotNull,
      );
      expect(
        PositiveNumberValidator.validateOptionalPositivePrice(
          '-10000',
          fieldLabel: 'Harga maksimum',
        ),
        isNotNull,
      );
      expect(
        PositiveNumberValidator.validateOptionalPositivePrice(
          'lima puluh ribu',
          fieldLabel: 'Harga maksimum',
        ),
        isNotNull,
      );
    });
  });

  group('PositiveNumberValidator.validatePriceRange', () {
    test('menolak min > max atau batas <= 0', () {
      expect(
        PositiveNumberValidator.validatePriceRange(
          minPrice: 200000,
          maxPrice: 100000,
        ),
        isNotNull,
      );
      expect(
        PositiveNumberValidator.validatePriceRange(minPrice: 0, maxPrice: 50000),
        isNotNull,
      );
      expect(
        PositiveNumberValidator.validatePriceRange(minPrice: -5000),
        isNotNull,
      );
      expect(
        PositiveNumberValidator.validatePriceRange(maxPrice: 0),
        isNotNull,
      );
    });

    test('menerima rentang valid termasuk min == max dan parsial', () {
      expect(
        PositiveNumberValidator.validatePriceRange(
          minPrice: 50000,
          maxPrice: 150000,
        ),
        isNull,
      );
      expect(
        PositiveNumberValidator.validatePriceRange(
          minPrice: 75000,
          maxPrice: 75000,
        ),
        isNull,
      );
      expect(
        PositiveNumberValidator.validatePriceRange(minPrice: 50000),
        isNull,
      );
      expect(
        PositiveNumberValidator.validatePriceRange(maxPrice: 150000),
        isNull,
      );
      expect(
        PositiveNumberValidator.validatePriceRange(),
        isNull,
      );
    });
  });
}
