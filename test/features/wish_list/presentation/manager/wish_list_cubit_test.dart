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

  const productId = 'shirt-01';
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
      'emits [WishlistLoadingState, WishlistSuccessState] initially',
      () async {
        when(
          () => mockGet(),
        ).thenAnswer((_) async => const Right(emptyProducts));

        final states = <WishlistState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.getWishlist();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(states, [isA<WishlistLoadingState>(), isA<WishlistSuccessState>()]);
      },
    );

    test(
      'emits only [WishlistSuccessState] when already loaded',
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

        expect(states, [isA<WishlistSuccessState>()]);
      },
    );

    test('emits [WishlistLoadingState, WishlistUnauthorizedState]', () async {
      when(
        () => mockGet(),
      ).thenAnswer((_) async => Left(UnauthorizedFailure()));

      final states = <WishlistState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.getWishlist();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [
        isA<WishlistLoadingState>(),
        isA<WishlistUnauthorizedState>(),
      ]);
    });
  });

  group('toggle', () {
    test('calls AddToWishlistUseCase when not in favorites', () async {
      when(
        () => mockAdd(productId),
      ).thenAnswer((_) async => const Right(emptyProducts));

      await cubit.toggle(productId);

      verify(() => mockAdd(productId)).called(1);
      verifyNever(() => mockRemove(any()));
    });

    test('calls RemoveFromWishlistUseCase when already in favorites', () async {
      const existingList = [
        ProductEntity(
          id: productId,
          title: 'Oxford Cotton Shirt',
          description: 'Test Description',
          imageCover: 'https://example.com/image.png',
          price: 89900,
          rating: 4.5,
        ),
      ];
      when(
        () => mockGet(),
      ).thenAnswer((_) async => const Right(existingList));
      when(
        () => mockRemove(productId),
      ).thenAnswer((_) async => const Right(emptyProducts));

      await cubit.getWishlist();
      await cubit.toggle(productId);

      verify(() => mockRemove(productId)).called(1);
      verifyNever(() => mockAdd(any()));
    });
  });

  test('reset emits WishlistInitialState', () async {
    final states = <WishlistState>[];
    final sub = cubit.stream.listen(states.add);

    cubit.reset();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [isA<WishlistInitialState>()]);
  });
}
