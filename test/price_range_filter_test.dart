import 'package:flutter_test/flutter_test.dart';
import 'package:thriftstore_app/features/catalog/data/models/barang_model.dart';
import 'package:thriftstore_app/features/catalog/data/models/price_range_filter.dart';

void main() {
  const samplePrices = <int>[25000, 50000, 100000, 150000, 250000];

  group('PriceRangeFilter', () {
    test('filter inklusif min dan max', () {
      const filter = PriceRangeFilter(minPrice: 50000, maxPrice: 150000);
      expect(filter.isActive, isTrue);

      final matched = samplePrices.where(filter.matches).toList();
      expect(matched, equals(<int>[50000, 100000, 150000]));
    });

    test('filter hanya minPrice', () {
      const filter = PriceRangeFilter(minPrice: 150000);
      expect(filter.isActive, isTrue);

      final matched = samplePrices.where(filter.matches).toList();
      expect(matched, equals(<int>[150000, 250000]));
    });

    test('filter hanya maxPrice', () {
      const filter = PriceRangeFilter(maxPrice: 50000);
      expect(filter.isActive, isTrue);

      final matched = samplePrices.where(filter.matches).toList();
      expect(matched, equals(<int>[25000, 50000]));
    });

    test('PriceRangeFilter.empty menampilkan semua harga', () {
      expect(PriceRangeFilter.empty.isActive, isFalse);

      final matched = samplePrices.where(PriceRangeFilter.empty.matches).toList();
      expect(matched, equals(samplePrices));
    });
  });

  group('BarangModel JSON mapping', () {
    test('mempertahankan nama field wajib nama_barang, harga, stok, foto_barang', () {
      final model = BarangModel.fromJson(<String, dynamic>{
        'id': 'b-1',
        'seller_id': 'u-1',
        'nama_barang': 'Jaket Denim Vintage M',
        'harga': 145000,
        'stok': 2,
        'foto_barang': 'https://example.supabase.co/storage/v1/object/public/foto-barang/u-1/1.jpg',
        'kategori': 'Pakaian',
        'kondisi': 'Seperti Baru',
        'storage_path': 'u-1/1.jpg',
        'profiles': <String, dynamic>{'nama': 'Rak Preloved'},
      });

      expect(model.namaBarang, 'Jaket Denim Vintage M');
      expect(model.harga, 145000);
      expect(model.stok, 2);
      expect(model.sellerNama, 'Rak Preloved');

      final payload = model.toPayload(includeSellerId: true);
      expect(payload['nama_barang'], 'Jaket Denim Vintage M');
      expect(payload['harga'], 145000);
      expect(payload['stok'], 2);
      expect(payload['foto_barang'], model.fotoBarang);
      expect(payload['seller_id'], 'u-1');
    });
  });
}
