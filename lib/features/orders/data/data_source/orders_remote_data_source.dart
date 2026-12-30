import 'package:nova_store/features/orders/data/models/order_model.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';

abstract class OrdersRemoteDataSource {
  Future<PlaceOrderResult> placeOrder(PlaceOrderRequest request);
  Future<List<OrderModel>> getOrders();
}
