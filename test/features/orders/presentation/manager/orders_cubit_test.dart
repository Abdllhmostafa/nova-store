import 'package:dart_either/dart_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';
import 'package:nova_store/features/orders/domain/use_case/orders_use_cases.dart';
import 'package:nova_store/features/orders/presentation/manager/orders_cubit.dart';
import 'package:nova_store/features/orders/presentation/manager/orders_state.dart';

class MockGetOrdersUseCase extends Mock implements GetOrdersUseCase {}

void main() {
  late MockGetOrdersUseCase mockGetOrders;
  late OrdersCubit cubit;

  final fakeOrders = [
    OrderEntity(
      id: 'order-2',
      userId: 'alice',
      items: const [
        OrderItemEntity(
          sku: 'shirt-01-M-white',
          productId: 'shirt-01',
          unitPrice: 89900,
          quantity: 1,
        ),
      ],
      total: 89900,
      status: 'pending',
      paymentMethod: 'cod',
      createdAt: DateTime.utc(2026, 12, 30, 12, 0),
    ),
  ];

  setUp(() {
    mockGetOrders = MockGetOrdersUseCase();
    cubit = OrdersCubit(mockGetOrders);
  });

  tearDown(() => cubit.close());

  test('initial state is OrdersInitialState', () {
    expect(cubit.state, isA<OrdersInitialState>());
  });

  test('emits [OrdersLoadingState, OrdersSuccessState] on success', () async {
    when(() => mockGetOrders()).thenAnswer((_) async => Right(fakeOrders));

    final states = <OrdersState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getOrders();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [
      isA<OrdersLoadingState>(),
      isA<OrdersSuccessState>().having(
        (s) => s.orders.length,
        'length',
        1,
      ),
    ]);
  });

  test('emits OrdersUnauthorizedState on UnauthorizedFailure', () async {
    when(() => mockGetOrders())
        .thenAnswer((_) async => Left(UnauthorizedFailure()));

    final states = <OrdersState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getOrders();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [
      isA<OrdersLoadingState>(),
      isA<OrdersUnauthorizedState>(),
    ]);
  });

  test('emits OrdersErrorState on ServerFailure', () async {
    when(() => mockGetOrders())
        .thenAnswer((_) async => Left(ServerFailure('Failed to load orders')));

    final states = <OrdersState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getOrders();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [
      isA<OrdersLoadingState>(),
      isA<OrdersErrorState>().having(
        (s) => s.message,
        'message',
        'Failed to load orders',
      ),
    ]);
  });
}
