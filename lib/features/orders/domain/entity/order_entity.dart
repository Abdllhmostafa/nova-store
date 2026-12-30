class OrderItemEntity {
  final String sku;
  final String productId;

  /// Unit price in integer piasters (e.g. `89900` = `899 EGP`).
  final int unitPrice;
  final int quantity;

  const OrderItemEntity({
    required this.sku,
    required this.productId,
    required this.unitPrice,
    required this.quantity,
  });

  int get lineTotal => unitPrice * quantity;
}

class OrderEntity {
  final String id;
  final String userId;
  final List<OrderItemEntity> items;

  /// Total order amount in integer piasters, computed server-side.
  final int total;
  final String status;
  final String paymentMethod;
  final DateTime? createdAt;

  const OrderEntity({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.status,
    required this.paymentMethod,
    this.createdAt,
  });

  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);
}

class PlaceOrderRequest {
  final String deliveryAddress;
  final String phone;
  final String paymentMethod;

  const PlaceOrderRequest({
    required this.deliveryAddress,
    required this.phone,
    this.paymentMethod = 'cod',
  });
}

class PlaceOrderResult {
  final String orderId;

  /// Server-computed total in integer piasters.
  final int total;

  const PlaceOrderResult({
    required this.orderId,
    required this.total,
  });
}
