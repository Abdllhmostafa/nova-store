import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';
import 'package:nova_store/features/orders/domain/repo/orders_repo.dart';

@injectable
class PlaceOrderUseCase {
  final OrdersRepo _repo;
  PlaceOrderUseCase(this._repo);

  Future<Either<Failure, PlaceOrderResult>> call(PlaceOrderRequest request) =>
      _repo.placeOrder(request);
}

@injectable
class GetOrdersUseCase {
  final OrdersRepo _repo;
  GetOrdersUseCase(this._repo);

  Future<Either<Failure, List<OrderEntity>>> call() => _repo.getOrders();
}
