import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.sku,
    required super.productId,
    super.title = '',
    super.size = '',
    super.color = '',
    super.imageCover = '',
    required super.unitPrice,
    required super.quantity,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      sku: (map['sku'] as String?) ?? '',
      productId: (map['productId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      size: (map['size'] as String?) ?? '',
      color: (map['color'] as String?) ?? '',
      imageCover: (map['imageCover'] as String?) ?? '',
      unitPrice: (map['unitPrice'] as num?)?.toInt() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.userId,
    required super.items,
    required super.total,
    required super.status,
    required super.paymentMethod,
    super.deliveryAddress = '',
    super.phone = '',
    super.createdAt,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    final rawItems = map['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) => OrderItemModel.fromMap(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <OrderItemModel>[];

    final rawCreatedAt = map['createdAt'];
    DateTime? createdAt;
    if (rawCreatedAt is Timestamp) {
      createdAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      createdAt = rawCreatedAt;
    } else if (rawCreatedAt is String) {
      createdAt = DateTime.tryParse(rawCreatedAt);
    }

    return OrderModel(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      items: items,
      total: (map['total'] as num?)?.toInt() ?? 0,
      status: (map['status'] as String?) ?? 'pending',
      paymentMethod: (map['paymentMethod'] as String?) ?? 'cod',
      deliveryAddress: (map['deliveryAddress'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      createdAt: createdAt,
    );
  }
}
