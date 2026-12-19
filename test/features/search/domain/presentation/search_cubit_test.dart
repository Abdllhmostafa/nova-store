import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/search/domain/usecase/search_use_case.dart';
import 'package:nova_store/features/search/presentation/manager/search_cubit.dart';
import 'package:nova_store/features/search/presentation/manager/search_state.dart';

class MockSearchProductsUseCase extends Mock implements SearchProductsUseCase {}

void main() {
  late MockSearchProductsUseCase mockUseCase;
  late SearchCubit cubit;
  const p1 = ProductEntity(
    id: 'shirt-01',
    title: 'Oxford Cotton Shirt',
    description: 'Sample description',
    imageCover: 'https://example.com/cover.png',
    price: 89900,
    rating: 4.5,
    categoryName: 'Shirts',
  );
  const products = [p1];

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
      'emits SearchInitialState and does not call useCase when query is empty',
      () {
        cubit.search('   ');

        expect(cubit.state, isA<SearchInitialState>());
        verifyNever(() => mockUseCase(any(), any()));
      },
    );

    test('emits SearchSuccessState when results are found', () {
      when(() => mockUseCase(products, 'oxford')).thenReturn(const [p1]);

      cubit.search('oxford');

      expect(cubit.state, isA<SearchSuccessState>());
      final successState = cubit.state as SearchSuccessState;
      expect(successState.products, [p1]);
    });

    test('emits SearchEmptyState with trimmed query when no match', () {
      when(() => mockUseCase(products, '  jacket  ')).thenReturn(const []);

      cubit.search('  jacket  ');

      expect(cubit.state, isA<SearchEmptyState>());
      final emptyState = cubit.state as SearchEmptyState;
      expect(emptyState.query, 'jacket');
    });
  });
}
