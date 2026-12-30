import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/data/data_source/orders_remote_data_source.dart';
import 'package:nova_store/features/orders/data/models/order_model.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';

@LazySingleton(as: OrdersRemoteDataSource)
class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  OrdersRemoteDataSourceImpl(this._auth, this._firestore, this._functions);

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) throw UnauthorizedFailure();
    return user;
  }

  @override
  Future<PlaceOrderResult> placeOrder(PlaceOrderRequest request) async {
    _requireUser();

    final callable = _functions.httpsCallable('placeOrder');
    // Never send `total` to charge; only `expectedTotal` (stale-price guard) and `requestId`.
    final response = await callable.call<Map<String, dynamic>>({
      'deliveryAddress': request.deliveryAddress.trim(),
      'phone': request.phone.trim(),
      'paymentMethod': 'cod',
      'expectedTotal': request.expectedTotal,
      'requestId': request.requestId,
    });

    final data = response.data;
    final rawOrderId = data['orderId'];
    final rawTotal = data['total'];
    if (rawOrderId is! String ||
        rawOrderId.trim().isEmpty ||
        rawTotal is! int ||
        rawTotal <= 0) {
      throw ServerFailure('Invalid order confirmation received from server.');
    }

    return PlaceOrderResult(orderId: rawOrderId, total: rawTotal);
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final user = _requireUser();

    final snapshot = await _firestore
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        // TODO: paginate with startAfterDocument when orders exceed one page.
        .limit(20)
        .get();

    return snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
        .toList();
  }
}
