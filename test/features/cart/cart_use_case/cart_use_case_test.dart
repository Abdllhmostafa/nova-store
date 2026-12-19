import 'package:dart_either/dart_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';
import 'package:nova_store/features/cart/domain/repo/cart_repo.dart';
import 'package:nova_store/features/cart/domain/use_case/cart_use_cases.dart';

class MockCartRepo extends Mock implements CartRepo {}

void main() {
  late MockCartRepo mockRepo;
  late AddToCartUseCase addToCartUseCase;
  late RemoveCartItemUseCase removeCartItemUseCase;

  const fakeCart = CartEntity(items: []);
  const fakeItem = CartItemEntity(
    sku: 'shirt-01-M-white',
    productId: 'shirt-01',
    title: 'Oxford Cotton Shirt',
    imageCover: 'https://example.com/shirt.jpg',
    size: 'M',
    color: 'white',
    unitPrice: 89900,
    quantity: 1,
  );
  final fakeFailure = ServerFailure('Failed to update cart');

  setUp(() {
    mockRepo = MockCartRepo();
    addToCartUseCase = AddToCartUseCase(mockRepo);
    removeCartItemUseCase = RemoveCartItemUseCase(mockRepo);
  });

  group('AddToCartUseCase', () {
    test('returns Right(CartEntity) on success', () async {
      when(
        () => mockRepo.addToCart(fakeItem, maxStock: 9),
      ).thenAnswer((_) async => const Right(fakeCart));

      final result = await addToCartUseCase(fakeItem, maxStock: 9);

      expect(result.isRight, isTrue);
      expect(result.getOrNull(), fakeCart);
      verify(() => mockRepo.addToCart(fakeItem, maxStock: 9)).called(1);
    });

    test('returns Left(Failure) on failure', () async {
      when(
        () => mockRepo.addToCart(fakeItem, maxStock: 9),
      ).thenAnswer((_) async => Left(fakeFailure));

      final result = await addToCartUseCase(fakeItem, maxStock: 9);

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull(), fakeFailure);
    });
  });

  group('RemoveCartItemUseCase', () {
    const sku = 'shirt-01-M-white';

    test('returns Right(CartEntity) on success', () async {
      when(
        () => mockRepo.removeItem(sku),
      ).thenAnswer((_) async => const Right(fakeCart));

      final result = await removeCartItemUseCase(sku);

      expect(result.isRight, isTrue);
      verify(() => mockRepo.removeItem(sku)).called(1);
    });
  });
}
