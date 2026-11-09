import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/services/app_service.dart';
import 'package:nova_store/features/cart/data/data_source/cart_remote_data_source.dart';
import 'package:nova_store/features/cart/data/models/cart_model.dart';

@LazySingleton(as: CartRemoteDataSource)
class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final AppService _service;
  CartRemoteDataSourceImpl(this._service);

  @override
  Future<CartModel> getCart() async {
    try {
      return (await _service.getCart()).cart;
    } on DioException catch (e) {
      // المستخدم ملوش cart لسه: ده معناه سلة فاضية مش error
      if (e.response?.statusCode == 404) return const CartModel();
      rethrow;
    }
  }

  @override
  Future<void> addToCart(String productId) =>
      _service.addToCart({'productId': productId});

  @override
  Future<void> updateQuantity(String productId, int count) =>
      _service.updateCartItem(productId, {'count': count});

  @override
  Future<void> removeItem(String productId) =>
      _service.removeCartItem(productId);

  @override
  Future<void> clearCart() => _service.clearCart();
}
