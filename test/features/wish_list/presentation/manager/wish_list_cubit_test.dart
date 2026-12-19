import 'package:dart_either/dart_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/wish_list/domain/use_case/wish_list_use_case.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_state.dart';

class MockGetWishlistUseCase extends Mock implements GetWishlistUseCase {}

class MockAddToWishlistUseCase extends Mock implements AddToWishlistUseCase {}

class MockRemoveFromWishlistUseCase extends Mock
    implements RemoveFromWishlistUseCase {}

void main() {
  late MockGetWishlistUseCase mockGet;
  late MockAddToWishlistUseCase mockAdd;
  late MockRemoveFromWishlistUseCase mockRemove;
  late WishlistCubit cubit;

  const productId = '1';
  const emptyProducts = <ProductEntity>[];

  setUp(() {
    mockGet = MockGetWishlistUseCase();
    mockAdd = MockAddToWishlistUseCase();
    mockRemove = MockRemoveFromWishlistUseCase();
    cubit = WishlistCubit(mockGet, mockAdd, mockRemove);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('initial state is WishlistInitialState', () {
    expect(cubit.state, isA<WishlistInitialState>());
  });

  group('getWishlist', () {
    test(
      'emits [WishlistLoadingState, WishlistSuccessState] when state is not WishlistSuccessState',
      () async {
        when(
          () => mockGet(),
        ).thenAnswer((_) async => const Right(emptyProducts));

        final states = <WishlistState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getWishlist();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 2);
        expect(states[0], isA<WishlistLoadingState>());
        expect(states[1], isA<WishlistSuccessState>());
        verify(() => mockGet()).called(1);
        verifyNoMoreInteractions(mockGet);
      },
    );

    test(
      'emits only [WishlistSuccessState] without WishlistLoadingState when already WishlistSuccessState',
      () async {
        when(
          () => mockGet(),
        ).thenAnswer((_) async => const Right(emptyProducts));
        await cubit.getWishlist();

        final states = <WishlistState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getWishlist();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(states[0], isA<WishlistSuccessState>());
        verify(() => mockGet()).called(2);
      },
    );

    test(
      'emits [WishlistLoadingState, WishlistErrorState] on ServerFailure',
      () async {
        const message = 'failed to load wishlist';
        when(
          () => mockGet(),
        ).thenAnswer((_) async => Left(ServerFailure(message)));

        final states = <WishlistState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getWishlist();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 2);
        expect(states[0], isA<WishlistLoadingState>());
        expect(
          states[1],
          isA<WishlistErrorState>().having(
            (s) => s.message,
            'message',
            message,
          ),
        );
      },
    );

    test(
      'emits [WishlistLoadingState, WishlistUnauthorizedState] on UnauthorizedFailure',
      () async {
        when(
          () => mockGet(),
        ).thenAnswer((_) async => Left(UnauthorizedFailure('Unauthorized')));

        final states = <WishlistState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getWishlist();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 2);
        expect(states[0], isA<WishlistLoadingState>());
        expect(states[1], isA<WishlistUnauthorizedState>());
      },
    );
  });

  group('toggle', () {
    test(
      'calls AddToWishlistUseCase and emits [WishlistSuccessState] when product is not in favorites',
      () async {
        when(
          () => mockAdd(productId),
        ).thenAnswer((_) async => const Right(emptyProducts));

        final states = <WishlistState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.toggle(productId);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(states[0], isA<WishlistSuccessState>());
        verify(() => mockAdd(productId)).called(1);
        verifyNever(() => mockRemove(any()));
      },
    );

    test(
      'calls RemoveFromWishlistUseCase when product id is already in WishlistSuccessState.ids',
      () async {
        final existingList = [
          ProductEntity(
            id: productId,
            title: 'Test Product',
            description: 'Test Description',
            imageCover: 'https://example.com/image.png',
            price: 100,
            ratingsAverage: 4.5,
          ),
        ];
        when(() => mockGet()).thenAnswer((_) async => Right(existingList));
        when(
          () => mockRemove(productId),
        ).thenAnswer((_) async => const Right(emptyProducts));

        await cubit.getWishlist();

        final states = <WishlistState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.toggle(productId);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states.length, 1);
        expect(states[0], isA<WishlistSuccessState>());
        verify(() => mockRemove(productId)).called(1);
        verifyNever(() => mockAdd(any()));
      },
    );

    test('emits [WishlistUnauthorizedState] on UnauthorizedFailure', () async {
      when(
        () => mockAdd(productId),
      ).thenAnswer((_) async => Left(UnauthorizedFailure('Unauthorized')));

      final states = <WishlistState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.toggle(productId);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.length, 1);
      expect(states[0], isA<WishlistUnauthorizedState>());
    });
  });

  group('reset', () {
    test('emits [WishlistInitialState] when reset is called', () async {
      final states = <WishlistState>[];
      final sub = cubit.stream.listen(states.add);

      cubit.reset();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [isA<WishlistInitialState>()]);
      expect(cubit.state, isA<WishlistInitialState>());
    });
  });
}
