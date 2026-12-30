class OrderItemEntity {
  final String sku;
  final String productId;

  /// Snapshot of the product at the time of the order. Never used for pricing.
  final String title;
  final String size;
  final String color;
  final String imageCover;

  /// Unit price in integer piasters (e.g. `89900` = `899 EGP`).
  final int unitPrice;
  final int quantity;

  const OrderItemEntity({
    required this.sku,
    required this.productId,
    this.title = '',
    this.size = '',
    this.color = '',
    this.imageCover = '',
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
  final String deliveryAddress;
  final String phone;
  final DateTime? createdAt;

  const OrderEntity({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.status,
    required this.paymentMethod,
    this.deliveryAddress = '',
    this.phone = '',
    this.createdAt,
  });

  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);
}

class PlaceOrderRequest {
  final String deliveryAddress;
  final String phone;
  final String paymentMethod;

  /// Client-displayed total in integer piasters used only to detect stale prices.
  final int expectedTotal;

  /// Client-generated idempotency key reused across retries of the same attempt.
  final String requestId;

  const PlaceOrderRequest({
    required this.deliveryAddress,
    required this.phone,
    this.paymentMethod = 'cod',
    required this.expectedTotal,
    required this.requestId,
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
