import 'package:nova_store/features/cart/data/models/cart_model.dart';

abstract class CartRemoteDataSource {
  Future<CartModel> getCart();
  Future<void> addToCart(String productId);
  Future<void> updateQuantity(String productId, int count);
  Future<void> removeItem(String productId);
  Future<void> clearCart();
}
