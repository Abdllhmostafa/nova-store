import 'package:nova_store/features/orders/domain/entity/order_entity.dart';

abstract class OrdersState {}

class OrdersInitialState extends OrdersState {}

class OrdersLoadingState extends OrdersState {}

class OrdersSuccessState extends OrdersState {
  final List<OrderEntity> orders;
  OrdersSuccessState(this.orders);
}

class OrdersErrorState extends OrdersState {
  final String message;
  OrdersErrorState(this.message);
}

class OrdersUnauthorizedState extends OrdersState {}
