import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/data/data_source/orders_remote_data_source.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';
import 'package:nova_store/features/orders/domain/repo/orders_repo.dart';

@LazySingleton(as: OrdersRepo)
class OrdersRepoImpl implements OrdersRepo {
  final OrdersRemoteDataSource _remote;

  OrdersRepoImpl(this._remote);

  @override
  Future<Either<Failure, PlaceOrderResult>> placeOrder(
    PlaceOrderRequest request,
  ) async {
    try {
      return Right(await _remote.placeOrder(request));
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<Failure, List<OrderEntity>>> getOrders() async {
    try {
      return Right(await _remote.getOrders());
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }
}
