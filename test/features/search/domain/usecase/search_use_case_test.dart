import 'package:flutter_test/flutter_test.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/search/domain/usecase/search_use_case.dart';

ProductEntity _makeProduct({
  required String id,
  required String title,
  String? categoryName,
  String? brandName,
}) {
  return ProductEntity(
    id: id,
    title: title,
    description: 'Sample description',
    imageCover: 'https://example.com/cover.png',
    price: 100,
    ratingsAverage: 4.5,
    categoryName: categoryName,
    brandName: brandName,
  );
}

void main() {
  late SearchProductsUseCase useCase;
  setUp(() {
    useCase = SearchProductsUseCase();
  });

  final p1 = _makeProduct(
    id: '1',
    title: 'iPhone 15 Pro Max',
    categoryName: 'Smartphones',
    brandName: 'Apple',
  );
  final p2 = _makeProduct(
    id: '2',
    title: 'Galaxy S24 Ultra',
    categoryName: 'Smartphones',
    brandName: 'Samsung',
  );
  final p3 = _makeProduct(
    id: '3',
    title: 'Running Shoes',
    categoryName: null,
    brandName: null,
  );

  final products = [p1, p2, p3];

  group('SearchProductsUseCase', () {
    test('returns empty list when query is empty or whitespace only', () {
      expect(useCase(products, ''), isEmpty);
      expect(useCase(products, '   '), isEmpty);
    });

    test(
      'matches case-insensitively across title, categoryName, and brandName',
      () {
        expect(useCase(products, 'IPHONE'), [p1]);
        expect(useCase(products, 'smartphones'), [p1, p2]);
        expect(useCase(products, 'apple'), [p1]);
      },
    );

    test('requires ALL words in a multi-word query to match', () {
      expect(useCase(products, 'apple pro'), [p1]);
      expect(useCase(products, 'apple ultra'), isEmpty);
    });

    test('handles null categoryName and brandName safely', () {
      expect(useCase(products, 'running'), [p3]);
    });

    test('returns empty list when no product matches query', () {
      expect(useCase(products, 'laptop'), isEmpty);
    });
  });
}
