import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';
import 'package:nova_store/features/orders/domain/use_case/orders_use_cases.dart';
import 'package:nova_store/features/orders/presentation/manager/checkout_state.dart';

@injectable
class CheckoutCubit extends Cubit<CheckoutState> {
  final PlaceOrderUseCase _placeOrder;

  CheckoutCubit(this._placeOrder) : super(CheckoutInitialState());

  Future<void> placeOrder({
    required String deliveryAddress,
    required String phone,
  }) async {
    emit(CheckoutLoadingState());
    final result = await _placeOrder(
      PlaceOrderRequest(
        deliveryAddress: deliveryAddress.trim(),
        phone: phone.trim(),
        paymentMethod: 'cod',
      ),
    );

    result.fold(
      ifLeft: (failure) => emit(
        failure is UnauthorizedFailure
            ? CheckoutUnauthorizedState()
            : CheckoutErrorState(failure.message),
      ),
      ifRight: (orderResult) => emit(CheckoutSuccessState(orderResult)),
    );
  }
}
