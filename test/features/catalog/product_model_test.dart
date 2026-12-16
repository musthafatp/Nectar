import 'package:nectar/features/catalog/data/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductModel.fromMap', () {
    test('parses numeric Supabase values', () {
      final product = ProductModel.fromSupabase({
        'id': 'p1',
        'name': 'Banana',
        'price': 3.25,
        'description': 'Ripe banana',
        'image': 'https://example.com/banana.png',
        'rating': 4.5,
        'review_count': 21,
        'quantity': '1kg',
      });

      expect(product.id, 'p1');
      expect(product.name, 'Banana');
      expect(product.price, 3.25);
      expect(product.reviewCount, 21);
    });

    test('parses string numbers and the images-list fallback', () {
      final product = ProductModel.fromMap('p2', {
        'name': 'Eggs',
        'price': '6.5',
        'images': ['https://example.com/eggs.png'],
        'rating': '4',
        'reviewCount': '9',
      });

      expect(product.price, 6.5);
      expect(product.rating, 4.0);
      expect(product.reviewCount, 9);
      expect(product.image, 'https://example.com/eggs.png');
    });

    test('missing fields fall back to safe defaults', () {
      final product = ProductModel.fromMap('p3', {});

      expect(product.name, '');
      expect(product.price, 0.0);
      expect(product.image, '');
      expect(product.description, 'No description available.');
    });
  });
}
