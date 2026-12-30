import 'package:nova_store/features/orders/domain/entity/order_entity.dart';

abstract class CheckoutState {}

class CheckoutInitialState extends CheckoutState {}

class CheckoutLoadingState extends CheckoutState {}

class CheckoutSuccessState extends CheckoutState {
  final PlaceOrderResult result;
  CheckoutSuccessState(this.result);
}

class CheckoutErrorState extends CheckoutState {
  final String message;
  final bool isNetworkError;
  CheckoutErrorState(this.message, {this.isNetworkError = false});
}

class CheckoutUnauthorizedState extends CheckoutState {}
