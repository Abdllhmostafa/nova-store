import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/data/data_source/cart_remote_data_source.dart';
import 'package:nova_store/features/cart/data/models/cart_model.dart';
import 'package:nova_store/features/cart/data/repo_imp/cart_repo_imp.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

class MockCartRemoteDataSource extends Mock implements CartRemoteDataSource {}

void main() {
  late MockCartRemoteDataSource mockRemote;
  late CartRepoImpl repo;
  const fakeCart = CartModel(items: []);
  const fakeItem = CartItemEntity(
    sku: 'shirt-01-M-white',
    productId: 'shirt-01',
    title: 'Oxford Cotton Shirt',
    imageCover: 'https://example.com/shirt.jpg',
    size: 'M',
    color: 'white',
    colorHex: '#f4f2ee',
    unitPrice: 89900,
    quantity: 1,
  );
  final exception = Exception('Error');

  setUp(() {
    mockRemote = MockCartRemoteDataSource();
    repo = CartRepoImpl(mockRemote);
  });

  group('AddToCart', () {
    test('returns Right(CartEntity) and fetches cart on success', () async {
      when(
        () => mockRemote.addToCart(fakeItem, maxStock: 9),
      ).thenAnswer((_) async {});
      when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);

      final result = await repo.addToCart(fakeItem, maxStock: 9);

      expect(result.isRight, isTrue);
      expect(result.getOrNull(), fakeCart);
      verifyInOrder([
        () => mockRemote.addToCart(fakeItem, maxStock: 9),
        () => mockRemote.getCart(),
      ]);
      verifyNoMoreInteractions(mockRemote);
    });

    test('returns Left(Failure) when addToCart fails', () async {
      when(
        () => mockRemote.addToCart(fakeItem, maxStock: 9),
      ).thenThrow(exception);

      final result = await repo.addToCart(fakeItem, maxStock: 9);

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull(), isA<Failure>());
      verify(() => mockRemote.addToCart(fakeItem, maxStock: 9)).called(1);
      verifyNever(() => mockRemote.getCart());
    });
  });

  group('updateQuantity', () {
    const sku = 'shirt-01-M-white';
    const count = 2;

    test('returns Right(CartEntity) and fetches cart on success', () async {
      when(
        () => mockRemote.updateQuantity(sku, count),
      ).thenAnswer((_) async {});
      when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);

      final result = await repo.updateQuantity(sku, count);

      expect(result.isRight, isTrue);
      expect(result.getOrNull(), fakeCart);
      verifyInOrder([
        () => mockRemote.updateQuantity(sku, count),
        () => mockRemote.getCart(),
      ]);
    });

    test('returns Left(Failure) when updateQuantity fails', () async {
      when(() => mockRemote.updateQuantity(sku, count)).thenThrow(exception);

      final result = await repo.updateQuantity(sku, count);

      expect(result.isLeft, isTrue);
      verifyNever(() => mockRemote.getCart());
    });
  });

  group('removeItem', () {
    const sku = 'shirt-01-M-white';

    test('returns Right(CartEntity) and fetches cart on success', () async {
      when(() => mockRemote.removeItem(sku)).thenAnswer((_) async {});
      when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);

      final result = await repo.removeItem(sku);

      expect(result.isRight, isTrue);
      verifyInOrder([
        () => mockRemote.removeItem(sku),
        () => mockRemote.getCart(),
      ]);
    });
  });

  group('clearCart', () {
    test('returns Right(CartEntity) and fetches cart on success', () async {
      when(() => mockRemote.clearCart()).thenAnswer((_) async {});
      when(() => mockRemote.getCart()).thenAnswer((_) async => fakeCart);

      final result = await repo.clearCart();

      expect(result.isRight, isTrue);
      verifyInOrder([
        () => mockRemote.clearCart(),
        () => mockRemote.getCart(),
      ]);
    });
  });
}
