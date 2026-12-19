import 'package:nova_store/features/cart/data/models/cart_model.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

abstract class CartRemoteDataSource {
  Future<CartModel> getCart();
  Future<void> addToCart(CartItemEntity item, {int? maxStock});
  Future<void> updateQuantity(String sku, int count);
  Future<void> removeItem(String sku);
  Future<void> clearCart();
}
