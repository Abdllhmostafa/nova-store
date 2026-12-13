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
  final fakeFailure = ServerFailure('Failed to update cart');
  setUp(() {
    mockRepo = MockCartRepo();
    addToCartUseCase = AddToCartUseCase(mockRepo);
    removeCartItemUseCase = RemoveCartItemUseCase(mockRepo);
  });

  group('AddToCartUseCase', () {
    test(
      'returns Either.right(CartEntity) when adding product succeeds',
      () async {
        const productId = 'prod_101';
        when(
          () => mockRepo.addToCart(productId),
        ).thenAnswer((_) async => Either.right(fakeCart));
        final result = await addToCartUseCase(productId);
        expect(result.isRight, isTrue);
        expect(result.getOrNull(), fakeCart);
        verify(() => mockRepo.addToCart(productId)).called(1);
      },
    );
    test(
      'returns Either.left(CartEntity) when adding product failed',
      () async {
        const productId = 'prod_101';
        when(
          () => mockRepo.addToCart(productId),
        ).thenAnswer((_) async => Either.left(fakeFailure));
        final result = await addToCartUseCase(productId);
        expect(result.isLeft, isTrue);
        expect(result.leftOrNull(), fakeFailure);
        verify(() => mockRepo.addToCart(productId)).called(1);
        verifyNoMoreInteractions(mockRepo);
      },
    );
  });
  group('RemoveCartItemUseCase', () {
    test(
      "returns Either.right(CartEntity) when remove product succeeds",
      () async {
        const productId = "prod_101";
        when(
          () => mockRepo.removeItem(productId),
        ).thenAnswer((_) async => Either.right(fakeCart));
        final result = await removeCartItemUseCase(productId);
        expect(result.isRight, isTrue);
        expect(result.getOrNull(), fakeCart);
        verify(() => mockRepo.removeItem(productId)).called(1);
        verifyNoMoreInteractions(mockRepo);
      },
    );
    test(
      'returns Either.left(CartEntity) when remove product failed',
      () async {
        const productId = 'prod_101';
        when(
          () => mockRepo.removeItem(productId),
        ).thenAnswer((_) async => Either.left(fakeFailure));
        final result = await removeCartItemUseCase(productId);
        expect(result.isLeft, isTrue);
        expect(result.leftOrNull(), fakeFailure);
        verify(() => mockRepo.removeItem(productId)).called(1);
        verifyNoMoreInteractions(mockRepo);
      },
    );
  });
}
