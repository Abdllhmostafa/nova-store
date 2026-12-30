import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_store/features/orders/data/models/order_model.dart';

void main() {
  group('OrderModel.fromMap', () {
    test('parses complete order document with integer piasters', () {
      final createdAt = DateTime.utc(2026, 12, 30, 14, 0);
      final order = OrderModel.fromMap('order-123', {
        'userId': 'alice',
        'items': [
          {
            'sku': 'shirt-01-M-white',
            'productId': 'shirt-01',
            'unitPrice': 89900,
            'quantity': 2,
          },
          {
            'sku': 'trouser-01-32-navy',
            'productId': 'trouser-01',
            'unitPrice': 120000,
            'quantity': 1,
          },
        ],
        'total': 299800,
        'status': 'pending',
        'paymentMethod': 'cod',
        'createdAt': Timestamp.fromDate(createdAt),
      });

      expect(order.id, 'order-123');
      expect(order.userId, 'alice');
      expect(order.total, 299800);
      expect(order.total, isA<int>());
      expect(order.status, 'pending');
      expect(order.paymentMethod, 'cod');
      expect(order.createdAt?.toUtc(), createdAt);
      expect(order.itemsCount, 3);
      expect(order.items.length, 2);
      expect(order.items.first.unitPrice, 89900);
      expect(order.items.first.lineTotal, 179800);
    });

    test('handles missing optional fields safely', () {
      final order = OrderModel.fromMap('order-empty', {});

      expect(order.id, 'order-empty');
      expect(order.items, isEmpty);
      expect(order.total, 0);
      expect(order.status, 'pending');
      expect(order.paymentMethod, 'cod');
      expect(order.createdAt, isNull);
    });
  });
}
