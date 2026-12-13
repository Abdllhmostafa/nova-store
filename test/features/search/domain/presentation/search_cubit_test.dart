import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/search/domain/usecase/search_use_case.dart';
import 'package:nova_store/features/search/presentation/manager/search_cubit.dart';
import 'package:nova_store/features/search/presentation/manager/search_state.dart';

class MockSearchProductsUseCase extends Mock implements SearchProductsUseCase {}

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
  late MockSearchProductsUseCase mockUseCase;
  late SearchCubit cubit;
  final p1 = _makeProduct(
    id: '1',
    title: 'iPhone 15 Pro Max',
    categoryName: 'Smartphones',
    brandName: 'Apple',
  );
  final products = [p1];
  setUp(() {
    mockUseCase = MockSearchProductsUseCase();
    cubit = SearchCubit(mockUseCase);
    cubit.load(products);
  });
  tearDown(() async {
    await cubit.close();
  });
  group('SearchCubit', () {
    test('initial state is SearchInitialState', () {
      expect(cubit.state, isA<SearchInitialState>());
    });

    test(
      'emits SearchInitialState and does not call useCase when query is empty or whitespace',
      () {
        cubit.search('   ');

        expect(cubit.state, isA<SearchInitialState>());
        verifyNever(() => mockUseCase(any(), any()));
      },
    );

    test(
      'emits SearchSuccessState with matching products when results are found',
      () {
        // Arrange
        when(() => mockUseCase(products, 'iphone')).thenReturn([p1]);

        // Act
        cubit.search('iphone');

        // Assert
        expect(cubit.state, isA<SearchSuccessState>());
        final successState = cubit.state as SearchSuccessState;
        expect(successState.products, [p1]);
        verify(() => mockUseCase(products, 'iphone')).called(1);
      },
    );

    test(
      'emits SearchEmptyState with trimmed query when no products match',
      () {
        // Arrange
        when(() => mockUseCase(products, '  laptop  ')).thenReturn([]);

        // Act
        cubit.search('  laptop  ');

        // Assert
        expect(cubit.state, isA<SearchEmptyState>());
        final emptyState = cubit.state as SearchEmptyState;
        expect(emptyState.query, 'laptop');
        verify(() => mockUseCase(products, '  laptop  ')).called(1);
      },
    );
  });
}
