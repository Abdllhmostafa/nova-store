import 'package:flutter_test/flutter_test.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/search/domain/usecase/search_use_case.dart';

ProductEntity _makeProduct({
  required String id,
  required String title,
  String titleAr = '',
  String categoryName = '',
  String categoryNameAr = '',
  List<String> colors = const [],
  List<String> searchKeywords = const [],
}) {
  return ProductEntity(
    id: id,
    title: title,
    titleAr: titleAr,
    description: 'Sample description',
    imageCover: 'https://example.com/cover.png',
    price: 89900,
    rating: 4.5,
    categoryName: categoryName,
    categoryNameAr: categoryNameAr,
    colors: colors,
    searchKeywords: searchKeywords,
  );
}

void main() {
  late SearchProductsUseCase useCase;
  setUp(() {
    useCase = SearchProductsUseCase();
  });

  final p1 = _makeProduct(
    id: 'shirt-01',
    title: 'Oxford Cotton Shirt',
    titleAr: 'قميص أوكسفورد قطن',
    categoryName: 'Shirts',
    categoryNameAr: 'قمصان',
    colors: const ['white', 'light-blue'],
    searchKeywords: const ['oxford cotton shirt', 'قميص أوكسفورد قطن'],
  );
  final p2 = _makeProduct(
    id: 'trouser-01',
    title: 'Slim Chino Trousers',
    titleAr: 'بنطلون تشينو سليم',
    categoryName: 'Trousers',
    categoryNameAr: 'بناطيل',
    colors: const ['beige', 'navy'],
  );
  final p3 = _makeProduct(
    id: 'dress-01',
    title: 'Linen Summer Dress',
  );

  final products = [p1, p2, p3];

  group('SearchProductsUseCase', () {
    test('returns empty list when query is empty or whitespace only', () {
      expect(useCase(products, ''), isEmpty);
      expect(useCase(products, '   '), isEmpty);
    });

    test('matches case-insensitively across title, categoryName, and colors', () {
      expect(useCase(products, 'OXFORD'), [p1]);
      expect(useCase(products, 'trousers'), [p2]);
      expect(useCase(products, 'light-blue'), [p1]);
    });

    test('matches Arabic titles and categories', () {
      expect(useCase(products, 'قميص'), [p1]);
      expect(useCase(products, 'بناطيل'), [p2]);
    });

    test('requires ALL words in a multi-word query to match', () {
      expect(useCase(products, 'shirts white'), [p1]);
      expect(useCase(products, 'shirts navy'), isEmpty);
    });

    test('handles empty optional fields safely', () {
      expect(useCase(products, 'linen'), [p3]);
    });

    test('returns empty list when no product matches query', () {
      expect(useCase(products, 'laptop'), isEmpty);
    });
  });
}
