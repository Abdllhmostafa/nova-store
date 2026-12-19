import 'package:flutter_test/flutter_test.dart';
import 'package:nova_store/features/layout/data/models/category_model.dart';
import 'package:nova_store/features/layout/data/models/products_model.dart';

void main() {
  group('CategoryModel.fromMap', () {
    test('parses nova_catalog category schema', () {
      final model = CategoryModel.fromMap('shirts', {
        'name': 'Shirts',
        'nameAr': 'قمصان',
        'imageUrl': 'https://example.com/shirts.jpg',
        'order': 1,
        'isActive': true,
      });

      expect(model.id, 'shirts');
      expect(model.name, 'Shirts');
      expect(model.nameAr, 'قمصان');
      expect(model.imageUrl, 'https://example.com/shirts.jpg');
      expect(model.order, 1);
      expect(model.isActive, isTrue);
    });
  });

  group('ProductModel.fromMap', () {
    test('parses nova_catalog product schema with variants and discount', () {
      final model = ProductModel.fromMap('shirt-01', {
        'title': 'Oxford Cotton Shirt',
        'titleAr': 'قميص أوكسفورد قطن',
        'description': 'قميص أوكسفورد من قطن 100%',
        'categoryId': 'shirts',
        'categoryName': 'Shirts',
        'categoryNameAr': 'قمصان',
        'price': 89900,
        'oldPrice': 109900,
        'imageCover': 'https://example.com/cover.jpg',
        'images': ['https://example.com/cover.jpg', 'https://example.com/2.jpg'],
        'sizes': ['S', 'M', 'L', 'XL'],
        'colors': ['white', 'light-blue'],
        'variantKeys': ['M|light-blue', 'M|white'],
        'variants': [
          {
            'sku': 'shirt-01-M-white',
            'size': 'M',
            'color': 'white',
            'colorHex': '#f4f2ee',
            'stock': 9,
          },
          {
            'sku': 'shirt-01-M-light-blue',
            'size': 'M',
            'color': 'light-blue',
            'colorHex': '#a8c6e0',
            'stock': 0,
          },
        ],
        'quantity': 9,
        'rating': 3.9,
        'ratingCount': 10,
        'sold': 24,
        'isActive': true,
        'searchKeywords': ['oxford cotton shirt', 'shirts', 'قمصان'],
        'order': 1,
      });

      expect(model.id, 'shirt-01');
      expect(model.price, 89900);
      expect(model.oldPrice, 109900);
      expect(model.hasDiscount, isTrue);
      expect(model.inStock, isTrue);
      expect(model.findVariant('M', 'white')?.inStock, isTrue);
      expect(model.findVariant('M', 'light-blue')?.inStock, isFalse);
      expect(model.findVariant('XL', 'black'), isNull);
    });

    test('reports hasDiscount as false when oldPrice is null or not greater', () {
      final noOld = ProductModel.fromMap('p1', {
        'title': 'Shirt',
        'description': '',
        'price': 74900,
        'oldPrice': null,
        'imageCover': '',
      });
      final sameOld = ProductModel.fromMap('p2', {
        'title': 'Shirt',
        'description': '',
        'price': 74900,
        'oldPrice': 74900,
        'imageCover': '',
      });

      expect(noOld.hasDiscount, isFalse);
      expect(sameOld.hasDiscount, isFalse);
    });
  });
}
