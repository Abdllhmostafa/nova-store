import 'package:dart_either/dart_either.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

abstract class CartRepo {
  Future<Either<Failure, CartEntity>> getCart();
  Future<Either<Failure, CartEntity>> addToCart(String productId);
  Future<Either<Failure, CartEntity>> updateQuantity(
    String productId,
    int count,
  );
  Future<Either<Failure, CartEntity>> removeItem(String productId);
  Future<Either<Failure, CartEntity>> clearCart();
}
