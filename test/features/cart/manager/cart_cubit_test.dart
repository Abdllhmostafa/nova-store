import 'package:dart_either/dart_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/data/models/cart_model.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';
import 'package:nova_store/features/cart/domain/use_case/cart_use_cases.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_state.dart';

class MockGetCartUseCase extends Mock implements GetCartUseCase {}

class MockAddToCartUseCase extends Mock implements AddToCartUseCase {}

class MockUpdateCartItemUseCase extends Mock implements UpdateCartItemUseCase {}

class MockRemoveCartItemUseCase extends Mock implements RemoveCartItemUseCase {}

class MockClearCartUseCase extends Mock implements ClearCartUseCase {}

void main() {
  late MockGetCartUseCase mockGetCartUseCase;
  late MockAddToCartUseCase mockAddToCartUseCase;
  late MockUpdateCartItemUseCase mockUpdateCartItemUseCase;
  late MockRemoveCartItemUseCase mockRemoveCartItemUseCase;
  late MockClearCartUseCase mockClearCartUseCase;
  late CartCubit cubit;

  const fakeCart = CartModel(items: []);
  const sku = 'shirt-01-M-white';
  const count = 2;
  const fakeItem = CartItemEntity(
    sku: sku,
    productId: 'shirt-01',
    title: 'Oxford Cotton Shirt',
    imageCover: 'https://example.com/shirt.jpg',
    size: 'M',
    color: 'white',
    unitPrice: 89900,
    quantity: 1,
  );

  setUp(() {
    mockGetCartUseCase = MockGetCartUseCase();
    mockAddToCartUseCase = MockAddToCartUseCase();
    mockUpdateCartItemUseCase = MockUpdateCartItemUseCase();
    mockRemoveCartItemUseCase = MockRemoveCartItemUseCase();
    mockClearCartUseCase = MockClearCartUseCase();
    cubit = CartCubit(
      mockGetCartUseCase,
      mockAddToCartUseCase,
      mockUpdateCartItemUseCase,
      mockRemoveCartItemUseCase,
      mockClearCartUseCase,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  test('initial state is CartInitialState', () {
    expect(cubit.state, isA<CartInitialState>());
  });

  group('getCart', () {
    test('emits [CartLoadingState, CartSuccessState] on success', () async {
      when(
        () => mockGetCartUseCase(),
      ).thenAnswer((_) async => const Right(fakeCart));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.getCart();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [isA<CartLoadingState>(), isA<CartSuccessState>()]);
    });

    test(
      'emits [CartLoadingState, CartUnauthorizedState] on UnauthorizedFailure',
      () async {
        when(
          () => mockGetCartUseCase(),
        ).thenAnswer((_) async => Left(UnauthorizedFailure()));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getCart();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states, [isA<CartLoadingState>(), isA<CartUnauthorizedState>()]);
      },
    );
  });

  group('addToCart', () {
    test('emits [CartSuccessState] on success', () async {
      when(
        () => mockAddToCartUseCase(fakeItem, maxStock: 9),
      ).thenAnswer((_) async => const Right(fakeCart));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.addToCart(fakeItem, maxStock: 9);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [isA<CartSuccessState>()]);
      verify(() => mockAddToCartUseCase(fakeItem, maxStock: 9)).called(1);
    });

    test('emits [CartErrorState] on failure', () async {
      when(
        () => mockAddToCartUseCase(fakeItem, maxStock: 0),
      ).thenAnswer((_) async => Left(ServerFailure('Out of stock')));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.addToCart(fakeItem, maxStock: 0);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [
        isA<CartErrorState>().having(
          (s) => s.message,
          'message',
          'Out of stock',
        ),
      ]);
    });
  });

  group('updateQuantity', () {
    test('updates quantity by sku when count >= 1', () async {
      when(
        () => mockUpdateCartItemUseCase(sku, count),
      ).thenAnswer((_) async => const Right(fakeCart));

      await cubit.updateQuantity(sku, count);

      verify(() => mockUpdateCartItemUseCase(sku, count)).called(1);
    });

    test('removes item when count < 1', () async {
      when(
        () => mockRemoveCartItemUseCase(sku),
      ).thenAnswer((_) async => const Right(fakeCart));

      await cubit.updateQuantity(sku, 0);

      verify(() => mockRemoveCartItemUseCase(sku)).called(1);
      verifyNever(() => mockUpdateCartItemUseCase(any(), any()));
    });
  });

  group('clear & reset', () {
    test('clear calls ClearCartUseCase', () async {
      when(
        () => mockClearCartUseCase(),
      ).thenAnswer((_) async => const Right(fakeCart));

      await cubit.clear();

      verify(() => mockClearCartUseCase()).called(1);
    });

    test('reset emits CartInitialState', () async {
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      cubit.reset();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [isA<CartInitialState>()]);
    });
  });
}
