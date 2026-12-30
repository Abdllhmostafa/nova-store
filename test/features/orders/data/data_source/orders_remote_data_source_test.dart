import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/orders/data/data_source/orders_remote_data_source_impl.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class MockHttpsCallable extends Mock implements HttpsCallable {}

class MockHttpsCallableResult extends Mock
    implements HttpsCallableResult<Map<String, dynamic>> {}

void main() {
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseFunctions mockFunctions;
  late MockHttpsCallable mockCallable;
  late MockHttpsCallableResult mockResult;
  late OrdersRemoteDataSourceImpl dataSource;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    mockFirestore = MockFirebaseFirestore();
    mockFunctions = MockFirebaseFunctions();
    mockCallable = MockHttpsCallable();
    mockResult = MockHttpsCallableResult();
    dataSource = OrdersRemoteDataSourceImpl(
      mockAuth,
      mockFirestore,
      mockFunctions,
    );
  });

  group('placeOrder', () {
    test('throws UnauthorizedFailure when user is signed out', () async {
      when(() => mockAuth.currentUser).thenReturn(null);

      await expectLater(
        () => dataSource.placeOrder(
          const PlaceOrderRequest(
            deliveryAddress: '12 Tahrir Square',
            phone: '01012345678',
          ),
        ),
        throwsA(isA<UnauthorizedFailure>()),
      );
      verifyNever(() => mockFunctions.httpsCallable(any()));
    });

    test(
      'sends strictly deliveryAddress, phone, and paymentMethod (never total)',
      () async {
        Map<String, dynamic>? capturedBody;

        when(() => mockAuth.currentUser).thenReturn(mockUser);
        when(() => mockFunctions.httpsCallable('placeOrder'))
            .thenReturn(mockCallable);
        when(() => mockCallable.call<Map<String, dynamic>>(any())).thenAnswer((
          invocation,
        ) async {
          capturedBody =
              invocation.positionalArguments.first as Map<String, dynamic>;
          return mockResult;
        });
        when(() => mockResult.data).thenReturn({
          'orderId': 'order-abc',
          'total': 179800,
        });

        final result = await dataSource.placeOrder(
          const PlaceOrderRequest(
            deliveryAddress: '  12 Tahrir Square, Cairo  ',
            phone: '  01012345678  ',
            paymentMethod: 'cod',
          ),
        );

        expect(capturedBody, isNotNull);
        expect(
          capturedBody!.keys.toSet(),
          {'deliveryAddress', 'phone', 'paymentMethod'},
        );
        expect(capturedBody!['deliveryAddress'], '12 Tahrir Square, Cairo');
        expect(capturedBody!['phone'], '01012345678');
        expect(capturedBody!['paymentMethod'], 'cod');
        expect(capturedBody!.containsKey('total'), isFalse);

        expect(result.orderId, 'order-abc');
        expect(result.total, 179800);
        expect(result.total, isA<int>());
      },
    );
  });

  group('ErrorHandler Cloud Functions mapping', () {
    test('maps EMPTY_CART error clearly', () {
      final err = FirebaseFunctionsException(
        code: 'failed-precondition',
        message: 'Your cart is empty.',
        details: {'code': 'EMPTY_CART'},
      );
      final failure = ErrorHandler.handle(err);
      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'Your cart is empty.');
    });

    test('maps INSUFFICIENT_STOCK error clearly', () {
      final err = FirebaseFunctionsException(
        code: 'resource-exhausted',
        message: 'Only 1 left in stock.',
        details: {'code': 'INSUFFICIENT_STOCK'},
      );
      final failure = ErrorHandler.handle(err);
      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'Only 1 left in stock.');
    });
  });
}
