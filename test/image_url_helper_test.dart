import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_admin/core/utils/image_url_helper.dart';
import 'package:vegham_admin/features/products/models/product_model.dart';

void main() {
  group('ImageUrlHelper.resolve', () {
    test('returns null for null, empty, or whitespace paths', () {
      expect(ImageUrlHelper.resolve(null), isNull);
      expect(ImageUrlHelper.resolve(''), isNull);
      expect(ImageUrlHelper.resolve('   '), isNull);
    });

    test('preserves absolute http and https URLs', () {
      expect(
        ImageUrlHelper.resolve('https://cdn.example.com/img.png'),
        'https://cdn.example.com/img.png',
      );
      expect(
        ImageUrlHelper.resolve('http://localhost:5001/api/products/images/123'),
        'http://localhost:5001/api/products/images/123',
      );
    });

    test('resolves /api/products/images/:id without duplicating /api', () {
      expect(
        ImageUrlHelper.resolve('/api/products/images/675abc123'),
        'http://localhost:5001/api/products/images/675abc123',
      );
      expect(
        ImageUrlHelper.resolve('api/products/images/675abc123'),
        'http://localhost:5001/api/products/images/675abc123',
      );
    });

    test('resolves relative paths under baseUrl', () {
      expect(
        ImageUrlHelper.resolve('/products/images/675abc123'),
        'http://localhost:5001/api/products/images/675abc123',
      );
    });
  });

  group('ProductModel.fromJson image field', () {
    test('parses nullable and non-empty image strings', () {
      final withImage = ProductModel.fromJson({
        '_id': '1',
        'name': 'Apple',
        'image': '/api/products/images/abc',
        'category': 'Fruits',
        'sellingPrice': 100,
        'unit': 'kg',
        'quantity': 10,
      });
      expect(withImage.image, '/api/products/images/abc');

      final withNullImage = ProductModel.fromJson({
        '_id': '2',
        'name': 'Banana',
        'image': null,
        'category': 'Fruits',
        'sellingPrice': 50,
        'unit': 'dozen',
        'quantity': 5,
      });
      expect(withNullImage.image, isNull);

      final withEmptyImage = ProductModel.fromJson({
        '_id': '3',
        'name': 'Milk',
        'image': '   ',
        'category': 'Dairy',
        'sellingPrice': 60,
        'unit': 'L',
        'quantity': 20,
      });
      expect(withEmptyImage.image, isNull);
    });
  });
}
