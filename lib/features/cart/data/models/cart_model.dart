import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.sku,
    required super.productId,
    required super.title,
    super.titleAr = '',
    required super.imageCover,
    required super.size,
    required super.color,
    super.colorHex = '#CCCCCC',
    required super.unitPrice,
    required super.quantity,
  });

  factory CartItemModel.fromMap(String sku, Map<String, dynamic> map) {
    return CartItemModel(
      sku: (map['sku'] as String?) ?? sku,
      productId: (map['productId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      titleAr: (map['titleAr'] as String?) ?? '',
      imageCover: (map['imageCover'] as String?) ?? '',
      size: (map['size'] as String?) ?? '',
      color: (map['color'] as String?) ?? '',
      colorHex: (map['colorHex'] as String?) ?? '#CCCCCC',
      unitPrice: (map['unitPrice'] as num?)?.toInt() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  static Map<String, dynamic> toMap(CartItemEntity item) => {
    'sku': item.sku,
    'productId': item.productId,
    'title': item.title,
    'titleAr': item.titleAr,
    'imageCover': item.imageCover,
    'size': item.size,
    'color': item.color,
    'colorHex': item.colorHex,
    'unitPrice': item.unitPrice,
    'quantity': item.quantity,
  };
}

class CartModel extends CartEntity {
  const CartModel({super.items, super.totalPrice});

  factory CartModel.fromItems(List<CartItemModel> items) {
    final total = items.fold<int>(0, (sum, i) => sum + i.lineTotal);
    return CartModel(items: items, totalPrice: total);
  }
}
