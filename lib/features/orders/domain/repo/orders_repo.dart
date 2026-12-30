import 'package:dart_either/dart_either.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';

abstract class OrdersRepo {
  Future<Either<Failure, PlaceOrderResult>> placeOrder(
    PlaceOrderRequest request,
  );
  Future<Either<Failure, List<OrderEntity>>> getOrders();
}
