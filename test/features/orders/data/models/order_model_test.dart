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
            'title': 'Oxford Cotton Shirt',
            'size': 'M',
            'color': 'white',
            'imageCover': 'https://example.com/shirt.jpg',
            'unitPrice': 89900,
            'quantity': 2,
          },
          {
            'sku': 'trouser-01-32-navy',
            'productId': 'trouser-01',
            'title': 'Chino Trouser',
            'size': '32',
            'color': 'navy',
            'imageCover': 'https://example.com/trouser.jpg',
            'unitPrice': 120000,
            'quantity': 1,
          },
        ],
        'total': 299800,
        'status': 'pending',
        'paymentMethod': 'cod',
        'deliveryAddress': '12 Tahrir Square, Cairo',
        'phone': '01012345678',
        'createdAt': Timestamp.fromDate(createdAt),
      });

      expect(order.id, 'order-123');
      expect(order.userId, 'alice');
      expect(order.total, 299800);
      expect(order.total, isA<int>());
      expect(order.status, 'pending');
      expect(order.paymentMethod, 'cod');
      expect(order.deliveryAddress, '12 Tahrir Square, Cairo');
      expect(order.phone, '01012345678');
      expect(order.createdAt?.toUtc(), createdAt);
      expect(order.itemsCount, 3);
      expect(order.items.length, 2);
      expect(order.items.first.title, 'Oxford Cotton Shirt');
      expect(order.items.first.size, 'M');
      expect(order.items.first.color, 'white');
      expect(order.items.first.imageCover, 'https://example.com/shirt.jpg');
      expect(order.items.first.unitPrice, 89900);
      expect(order.items.first.lineTotal, 179800);
    });

    test('handles missing optional fields safely', () {
      final order = OrderModel.fromMap('order-empty', {
        'items': [
          {
            'sku': 'shirt-01-M-white',
            'productId': 'shirt-01',
            'unitPrice': 89900,
            'quantity': 1,
          },
        ],
      });

      expect(order.id, 'order-empty');
      expect(order.items.length, 1);
      expect(order.items.first.title, '');
      expect(order.items.first.size, '');
      expect(order.items.first.color, '');
      expect(order.items.first.imageCover, '');
      expect(order.total, 0);
      expect(order.status, 'pending');
      expect(order.paymentMethod, 'cod');
      expect(order.deliveryAddress, '');
      expect(order.phone, '');
      expect(order.createdAt, isNull);
    });
  });
}
