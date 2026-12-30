import 'package:dart_either/dart_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';
import 'package:nova_store/features/orders/domain/use_case/orders_use_cases.dart';
import 'package:nova_store/features/orders/presentation/manager/checkout_cubit.dart';
import 'package:nova_store/features/orders/presentation/manager/checkout_state.dart';

class MockPlaceOrderUseCase extends Mock implements PlaceOrderUseCase {}

class FakePlaceOrderRequest extends Fake implements PlaceOrderRequest {}

void main() {
  late MockPlaceOrderUseCase mockPlaceOrder;
  late CheckoutCubit cubit;

  setUpAll(() {
    registerFallbackValue(FakePlaceOrderRequest());
  });

  setUp(() {
    mockPlaceOrder = MockPlaceOrderUseCase();
    cubit = CheckoutCubit(mockPlaceOrder);
  });

  tearDown(() => cubit.close());

  test('initial state is CheckoutInitialState', () {
    expect(cubit.state, isA<CheckoutInitialState>());
  });

  test('emits [CheckoutLoadingState, CheckoutSuccessState] on success', () async {
    PlaceOrderRequest? captured;
    when(() => mockPlaceOrder(any())).thenAnswer((inv) async {
      captured = inv.positionalArguments.first as PlaceOrderRequest;
      return const Right(PlaceOrderResult(orderId: 'order-1', total: 89900));
    });

    final states = <CheckoutState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.placeOrder(
      deliveryAddress: ' 12 Tahrir Square ',
      phone: ' 01012345678 ',
      expectedTotal: 89900,
    );
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [
      isA<CheckoutLoadingState>(),
      isA<CheckoutSuccessState>()
          .having((s) => s.result.orderId, 'orderId', 'order-1')
          .having((s) => s.result.total, 'total', 89900),
    ]);
    expect(captured?.deliveryAddress, '12 Tahrir Square');
    expect(captured?.phone, '01012345678');
    expect(captured?.paymentMethod, 'cod');
    expect(captured?.expectedTotal, 89900);
    expect(captured?.requestId, matches(RegExp(r'^[A-Za-z0-9_-]{8,64}$')));
  });

  test('reuses the same requestId across retry calls on the same cubit', () async {
    final ids = <String>[];
    when(() => mockPlaceOrder(any())).thenAnswer((inv) async {
      final req = inv.positionalArguments.first as PlaceOrderRequest;
      ids.add(req.requestId);
      return Left(NetworkFailure());
    });

    await cubit.placeOrder(
      deliveryAddress: '12 Tahrir Square',
      phone: '01012345678',
      expectedTotal: 89900,
    );
    await cubit.placeOrder(
      deliveryAddress: '12 Tahrir Square',
      phone: '01012345678',
      expectedTotal: 89900,
    );

    expect(ids.length, 2);
    expect(ids[0], ids[1]);
    expect(
      cubit.state,
      isA<CheckoutErrorState>().having(
        (s) => s.isNetworkError,
        'isNetworkError',
        isTrue,
      ),
    );
  });

  test('emits CheckoutUnauthorizedState on UnauthorizedFailure', () async {
    when(() => mockPlaceOrder(any()))
        .thenAnswer((_) async => Left(UnauthorizedFailure()));

    final states = <CheckoutState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.placeOrder(
      deliveryAddress: '12 Tahrir Square',
      phone: '01012345678',
      expectedTotal: 89900,
    );
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [
      isA<CheckoutLoadingState>(),
      isA<CheckoutUnauthorizedState>(),
    ]);
  });

  test('emits CheckoutErrorState on ServerFailure', () async {
    when(() => mockPlaceOrder(any()))
        .thenAnswer((_) async => Left(ServerFailure('Only 1 left in stock.')));

    final states = <CheckoutState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.placeOrder(
      deliveryAddress: '12 Tahrir Square',
      phone: '01012345678',
      expectedTotal: 89900,
    );
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [
      isA<CheckoutLoadingState>(),
      isA<CheckoutErrorState>().having(
        (s) => s.message,
        'message',
        'Only 1 left in stock.',
      ),
    ]);
  });
}
