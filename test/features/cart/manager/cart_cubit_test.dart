import 'package:dart_either/dart_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/data/models/cart_model.dart';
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

  const productId = '1';
  const count = 2;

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
    test(
      'emits [CartLoadingState, CartSuccessState] when getCart succeeds',
      () async {
        when(
          () => mockGetCartUseCase(),
        ).thenAnswer((_) async => Right(fakeCart));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getCart();

        await Future<void>.delayed(Duration.zero);
        await sub.cancel();
        expect(states.length, 2);
        expect(states[0], isA<CartLoadingState>());
        expect(
          states[1],
          isA<CartSuccessState>().having((s) => s.cart, 'cart', fakeCart),
        );
        verify(() => mockGetCartUseCase()).called(1);
        verifyNoMoreInteractions(mockGetCartUseCase);
      },
    );

    test(
      'emits [CartLoadingState, CartErrorState] when getCart fails with Failure',
      () async {
        const message = 'failed to fetch cart';
        when(
          () => mockGetCartUseCase(),
        ).thenAnswer((_) async => Left(ServerFailure(message)));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getCart();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 2);
        expect(states[0], isA<CartLoadingState>());
        expect(
          states[1],
          isA<CartErrorState>().having((s) => s.message, 'message', message),
        );
        verify(() => mockGetCartUseCase()).called(1);
        verifyNoMoreInteractions(mockGetCartUseCase);
      },
    );

    test(
      'emits [CartLoadingState, CartUnauthorizedState] when getCart fails with UnauthorizedFailure',
      () async {
        when(
          () => mockGetCartUseCase(),
        ).thenAnswer((_) async => Left(UnauthorizedFailure('Unauthorized')));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getCart();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 2);
        expect(states[0], isA<CartLoadingState>());
        expect(states[1], isA<CartUnauthorizedState>());
        verify(() => mockGetCartUseCase()).called(1);
        verifyNoMoreInteractions(mockGetCartUseCase);
      },
    );
  });

  group('addToCart', () {
    // ملحوظة: هنا مفيش CartLoadingState قبل النتيجة حسب سلوك الـ Cubit
    test('emits [CartSuccessState] when addToCart succeeds', () async {
      when(
        () => mockAddToCartUseCase(productId),
      ).thenAnswer((_) async => Right(fakeCart));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.addToCart(productId);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(
        states[0],
        isA<CartSuccessState>().having((s) => s.cart, 'cart', fakeCart),
      );
      verify(() => mockAddToCartUseCase(productId)).called(1);
      verifyNoMoreInteractions(mockAddToCartUseCase);
    });

    test('emits [CartErrorState] when addToCart fails with Failure', () async {
      const message = 'failed to add to cart';
      when(
        () => mockAddToCartUseCase(productId),
      ).thenAnswer((_) async => Left(ServerFailure(message)));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.addToCart(productId);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(
        states[0],
        isA<CartErrorState>().having((s) => s.message, 'message', message),
      );
      verify(() => mockAddToCartUseCase(productId)).called(1);
      verifyNoMoreInteractions(mockAddToCartUseCase);
    });

    test(
      'emits [CartUnauthorizedState] when addToCart fails with UnauthorizedFailure',
      () async {
        when(
          () => mockAddToCartUseCase(productId),
        ).thenAnswer((_) async => Left(UnauthorizedFailure('Unauthorized')));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.addToCart(productId);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(states[0], isA<CartUnauthorizedState>());
        verify(() => mockAddToCartUseCase(productId)).called(1);
        verifyNoMoreInteractions(mockAddToCartUseCase);
      },
    );
  });

  group('updateQuantity', () {
    // تأكد من ترتيب الباراميترات في updateQuantity عندك (productId, count)
    test('emits [CartSuccessState] when updateQuantity succeeds', () async {
      when(
        () => mockUpdateCartItemUseCase(productId, count),
      ).thenAnswer((_) async => Right(fakeCart));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.updateQuantity(productId, count);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(
        states[0],
        isA<CartSuccessState>().having((s) => s.cart, 'cart', fakeCart),
      );
      verify(() => mockUpdateCartItemUseCase(productId, count)).called(1);
      verifyNoMoreInteractions(mockUpdateCartItemUseCase);
    });

    test(
      'emits [CartErrorState] when updateQuantity fails with Failure',
      () async {
        const message = 'failed to update quantity';
        when(
          () => mockUpdateCartItemUseCase(productId, count),
        ).thenAnswer((_) async => Left(ServerFailure(message)));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.updateQuantity(productId, count);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(
          states[0],
          isA<CartErrorState>().having((s) => s.message, 'message', message),
        );
        verify(() => mockUpdateCartItemUseCase(productId, count)).called(1);
        verifyNoMoreInteractions(mockUpdateCartItemUseCase);
      },
    );

    test(
      'emits [CartUnauthorizedState] when updateQuantity fails with UnauthorizedFailure',
      () async {
        when(
          () => mockUpdateCartItemUseCase(productId, count),
        ).thenAnswer((_) async => Left(UnauthorizedFailure('Unauthorized')));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.updateQuantity(productId, count);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(states[0], isA<CartUnauthorizedState>());
        verify(() => mockUpdateCartItemUseCase(productId, count)).called(1);
        verifyNoMoreInteractions(mockUpdateCartItemUseCase);
      },
    );
  });

  group('removeItem', () {
    test('emits [CartSuccessState] when removeItem succeeds', () async {
      when(
        () => mockRemoveCartItemUseCase(productId),
      ).thenAnswer((_) async => Right(fakeCart));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.removeItem(productId);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(
        states[0],
        isA<CartSuccessState>().having((s) => s.cart, 'cart', fakeCart),
      );
      verify(() => mockRemoveCartItemUseCase(productId)).called(1);
      verifyNoMoreInteractions(mockRemoveCartItemUseCase);
    });

    test('emits [CartErrorState] when removeItem fails with Failure', () async {
      const message = 'failed to remove item';
      when(
        () => mockRemoveCartItemUseCase(productId),
      ).thenAnswer((_) async => Left(ServerFailure(message)));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.removeItem(productId);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(
        states[0],
        isA<CartErrorState>().having((s) => s.message, 'message', message),
      );
      verify(() => mockRemoveCartItemUseCase(productId)).called(1);
      verifyNoMoreInteractions(mockRemoveCartItemUseCase);
    });

    test(
      'emits [CartUnauthorizedState] when removeItem fails with UnauthorizedFailure',
      () async {
        when(
          () => mockRemoveCartItemUseCase(productId),
        ).thenAnswer((_) async => Left(UnauthorizedFailure('Unauthorized')));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.removeItem(productId);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(states[0], isA<CartUnauthorizedState>());
        verify(() => mockRemoveCartItemUseCase(productId)).called(1);
        verifyNoMoreInteractions(mockRemoveCartItemUseCase);
      },
    );
  });

  group('clear', () {
    test('emits [CartSuccessState] when clear succeeds', () async {
      when(
        () => mockClearCartUseCase(),
      ).thenAnswer((_) async => Right(fakeCart));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.clear();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(
        states[0],
        isA<CartSuccessState>().having((s) => s.cart, 'cart', fakeCart),
      );
      verify(() => mockClearCartUseCase()).called(1);
      verifyNoMoreInteractions(mockClearCartUseCase);
    });

    test('emits [CartErrorState] when clear fails with Failure', () async {
      const message = 'failed to clear cart';
      when(
        () => mockClearCartUseCase(),
      ).thenAnswer((_) async => Left(ServerFailure(message)));
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.clear();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(
        states[0],
        isA<CartErrorState>().having((s) => s.message, 'message', message),
      );
      verify(() => mockClearCartUseCase()).called(1);
      verifyNoMoreInteractions(mockClearCartUseCase);
    });

    test(
      'emits [CartUnauthorizedState] when clear fails with UnauthorizedFailure',
      () async {
        when(
          () => mockClearCartUseCase(),
        ).thenAnswer((_) async => Left(UnauthorizedFailure('Unauthorized')));
        final states = <CartState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.clear();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(states[0], isA<CartUnauthorizedState>());
        verify(() => mockClearCartUseCase()).called(1);
        verifyNoMoreInteractions(mockClearCartUseCase);
      },
    );
  });

  group('reset', () {
    test('emits [CartInitialState] when reset is called', () async {
      final states = <CartState>[];
      final sub = cubit.stream.listen(states.add);

      cubit.reset();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [isA<CartInitialState>()]);
      expect(cubit.state, isA<CartInitialState>());
    });
  });
}
