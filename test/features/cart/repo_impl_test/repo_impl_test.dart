import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/data/data_source/cart_remote_data_source.dart';
import 'package:nova_store/features/cart/data/models/cart_model.dart';
import 'package:nova_store/features/cart/data/repo_imp/cart_repo_imp.dart';

class MockCartRemoteDataSource extends Mock implements CartRemoteDataSource {}

void main() {
  late MockCartRemoteDataSource mockRemote;
  late CartRepoImpl repo;
  const fakeCart = CartModel(items: []);
  final exception = Exception("Error");
  setUp(() {
    mockRemote = MockCartRemoteDataSource();
    repo = CartRepoImpl(mockRemote);
  });
  group('AddToCart', () {
    const productId = "p1";
    test(
      'returns Right(CartEntity) and fetches cart when addToCart succeeds',
      () async {
        when(() => mockRemote.addToCart(productId)).thenAnswer((_) async {});
        when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);
        final result = await repo.addToCart(productId);
        expect(result.isRight, isTrue);
        expect(result.getOrNull(), fakeCart);
        verifyInOrder([
          () => mockRemote.addToCart(productId),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );
    test('return left(Failure) when addToCart failed', () async {
      when(() => mockRemote.addToCart(productId)).thenThrow(exception);
      final result = await repo.addToCart(productId);
      expect(result.isLeft, isTrue);
      expect(result.leftOrNull(), isA<Failure>());
      verify(() => mockRemote.addToCart(productId)).called(1);
      verifyNever(() => mockRemote.getCart());
      verifyNoMoreInteractions(mockRemote);
    });
    test(
      'returns Left(Failure) when addToCart succeeds but getCart throws',
      () async {
        // Arrange
        when(() => mockRemote.addToCart(productId)).thenAnswer((_) async {});
        when(() => mockRemote.getCart()).thenThrow(exception);

        // Act
        final result = await repo.addToCart(productId);

        // Assert
        expect(result.isLeft, isTrue);
        expect(result.leftOrNull(), isA<Failure>());
        verifyInOrder([
          () => mockRemote.addToCart(productId),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );
  });
  group('updateQuantity', () {
    test(
      'returns Right(CartEntity) and fetches cart when updateQuantity succeeds',
      () async {
        const productId = 'p1';
        const count = 2;
        when(
          () => mockRemote.updateQuantity(productId, count),
        ).thenAnswer((_) async => {});
        when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);

        final result = await repo.updateQuantity(productId, count);
        expect(result.isRight, isTrue);
        expect(result.getOrNull(), fakeCart);
        verifyInOrder([
          () => mockRemote.updateQuantity(productId, count),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );
    test('returns left(Failure)  when updateQuantity failed', () async {
      const productId = 'p1';
      const count = 2;
      when(
        () => mockRemote.updateQuantity(productId, count),
      ).thenThrow(exception);
      final result = await repo.updateQuantity(productId, count);

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull(), isA<Failure>());
      verify(() => mockRemote.updateQuantity(productId, count)).called(1);
      verifyNever(() => mockRemote.getCart());
      verifyNoMoreInteractions(mockRemote);
    });
    test(
      'returns Left(Failure) when updateCart succeeds but getCart throws',
      () async {
        const productId = 'p1';
        const count = 2;
        when(
          () => mockRemote.updateQuantity(productId, count),
        ).thenAnswer((_) async => {});
        when(() => mockRemote.getCart()).thenThrow(exception);
        final result = await repo.updateQuantity(productId, count);
        expect(result.isLeft, isTrue);
        expect(result.leftOrNull(), isA<Failure>());
        verifyInOrder([
          () => mockRemote.updateQuantity(productId, count),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );
  });
  group('removeItem', () {
    test(
      'returns Right(CartEntity) and fetches cart when removeItem succeeds',
      () async {
        const productId = 'p1';

        when(
          () => mockRemote.removeItem(productId),
        ).thenAnswer((_) async => {});
        when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);

        final result = await repo.removeItem(productId);
        expect(result.isRight, isTrue);
        expect(result.getOrNull(), fakeCart);
        verifyInOrder([
          () => mockRemote.removeItem(productId),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );
    test('returns left(Failure)  when removeItem failed', () async {
      const productId = 'p1';
      when(() => mockRemote.removeItem(productId)).thenThrow(exception);
      final result = await repo.removeItem(productId);

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull(), isA<Failure>());
      verify(() => mockRemote.removeItem(productId)).called(1);
      verifyNever(() => mockRemote.getCart());
      verifyNoMoreInteractions(mockRemote);
    });
    test(
      'returns Left(Failure) when removeItem succeeds but getCart throws',
      () async {
        const productId = 'p1';
        when(
          () => mockRemote.removeItem(productId),
        ).thenAnswer((_) async => {});
        when(() => mockRemote.getCart()).thenThrow(exception);
        final result = await repo.removeItem(productId);
        expect(result.isLeft, isTrue);
        expect(result.leftOrNull(), isA<Failure>());
        verifyInOrder([
          () => mockRemote.removeItem(productId),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );
  });
  group('clearCart', () {
    test(
      'returns Right(CartEntity) and fetches cart when clearCart succeeds',
      () async {
        // Arrange
        when(() => mockRemote.clearCart()).thenAnswer((_) async {});
        when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);

        // Act
        final result = await repo.clearCart();

        // Assert
        expect(result.isRight, isTrue);
        expect(result.getOrNull(), fakeCart);
        verifyInOrder([
          () => mockRemote.clearCart(),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );

    test('returns Left(Failure) when clearCart fails', () async {
      // Arrange
      when(() => mockRemote.clearCart()).thenThrow(exception);

      // Act
      final result = await repo.clearCart();

      // Assert
      expect(result.isLeft, isTrue);
      expect(result.leftOrNull(), isA<Failure>());
      verify(() => mockRemote.clearCart()).called(1);
      verifyNever(() => mockRemote.getCart());
      verifyNoMoreInteractions(mockRemote);
    });

    test(
      'returns Left(Failure) when clearCart succeeds but getCart throws',
      () async {
        // Arrange
        when(() => mockRemote.clearCart()).thenAnswer((_) async {});
        when(() => mockRemote.getCart()).thenThrow(exception);

        // Act
        final result = await repo.clearCart();

        // Assert
        expect(result.isLeft, isTrue);
        expect(result.leftOrNull(), isA<Failure>());
        verifyInOrder([
          () => mockRemote.clearCart(),
          () => mockRemote.getCart(),
        ]);
        verifyNoMoreInteractions(mockRemote);
      },
    );
  });
}
