import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

class CartItemModel extends CartItemEntity {
  CartItemModel({
    required super.productId,
    required super.title,
    required super.imageCover,
    required super.price,
    required super.quantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final product = json['product'];
    final Map p = product is Map ? product : const {};
    return CartItemModel(
      productId:
          (product is Map ? (product['_id'] ?? product['id']) : product)
              ?.toString() ??
          '',
      title: p['title'] ?? '',
      imageCover: p['imageCover'] ?? '',
      price: json['price'] ?? 0,
      quantity: json['count'] ?? 1,
    );
  }
}

class CartModel extends CartEntity {
  const CartModel({super.items, super.totalPrice});

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final list = json['products'] as List? ?? [];
    return CartModel(
      items: list
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalPrice: json['totalCartPrice'] ?? 0,
    );
  }
}

class CartResponseModel {
  final CartModel cart;
  CartResponseModel({required this.cart});

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return CartResponseModel(
      cart: data is Map<String, dynamic>
          ? CartModel.fromJson(data)
          : const CartModel(),
    );
  }
}
