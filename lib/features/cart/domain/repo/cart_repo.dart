import 'package:dart_either/dart_either.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

abstract class CartRepo {
  Future<Either<Failure, CartEntity>> getCart();
  Future<Either<Failure, CartEntity>> addToCart(
    CartItemEntity item, {
    int? maxStock,
  });
  Future<Either<Failure, CartEntity>> updateQuantity(String sku, int count);
  Future<Either<Failure, CartEntity>> removeItem(String sku);
  Future<Either<Failure, CartEntity>> clearCart();
}
