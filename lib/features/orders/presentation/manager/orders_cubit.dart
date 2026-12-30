import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/domain/use_case/orders_use_cases.dart';
import 'package:nova_store/features/orders/presentation/manager/orders_state.dart';

@injectable
class OrdersCubit extends Cubit<OrdersState> {
  final GetOrdersUseCase _getOrders;

  OrdersCubit(this._getOrders) : super(OrdersInitialState());

  Future<void> getOrders() async {
    emit(OrdersLoadingState());
    final result = await _getOrders();
    result.fold(
      ifLeft: (failure) => emit(
        failure is UnauthorizedFailure
            ? OrdersUnauthorizedState()
            : OrdersErrorState(failure.message),
      ),
      ifRight: (orders) => emit(OrdersSuccessState(orders)),
    );
  }
}
