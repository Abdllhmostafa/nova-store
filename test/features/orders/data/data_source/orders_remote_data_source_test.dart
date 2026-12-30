import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/error/error_handling.dart';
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
            expectedTotal: 89900,
            requestId: 'req_test_0001',
          ),
        ),
        throwsA(isA<UnauthorizedFailure>()),
      );
      verifyNever(() => mockFunctions.httpsCallable(any()));
    });

    test(
      'sends expectedTotal and requestId and never sends total',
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
          'orderId': 'req_test_0001',
          'total': 179800,
        });

        final result = await dataSource.placeOrder(
          const PlaceOrderRequest(
            deliveryAddress: '  12 Tahrir Square, Cairo  ',
            phone: '  01012345678  ',
            paymentMethod: 'cod',
            expectedTotal: 179800,
            requestId: 'req_test_0001',
          ),
        );

        expect(capturedBody, isNotNull);
        expect(
          capturedBody!.keys.toSet(),
          {
            'deliveryAddress',
            'phone',
            'paymentMethod',
            'expectedTotal',
            'requestId',
          },
        );
        expect(capturedBody!['deliveryAddress'], '12 Tahrir Square, Cairo');
        expect(capturedBody!['phone'], '01012345678');
        expect(capturedBody!['paymentMethod'], 'cod');
        expect(capturedBody!['expectedTotal'], 179800);
        expect(capturedBody!['requestId'], 'req_test_0001');
        expect(capturedBody!.containsKey('total'), isFalse);

        expect(result.orderId, 'req_test_0001');
        expect(result.total, 179800);
        expect(result.total, isA<int>());
      },
    );

    test('throws ServerFailure when callable response lacks orderId or positive total', () async {
      when(() => mockAuth.currentUser).thenReturn(mockUser);
      when(() => mockFunctions.httpsCallable('placeOrder'))
          .thenReturn(mockCallable);
      when(() => mockCallable.call<Map<String, dynamic>>(any()))
          .thenAnswer((_) async => mockResult);
      when(() => mockResult.data).thenReturn({'orderId': '', 'total': 0});

      await expectLater(
        () => dataSource.placeOrder(
          const PlaceOrderRequest(
            deliveryAddress: '12 Tahrir Square, Cairo',
            phone: '01012345678',
            expectedTotal: 179800,
            requestId: 'req_bad_0001',
          ),
        ),
        throwsA(isA<ServerFailure>()),
      );
    });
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

    test('maps PRICE_CHANGED error with previous and current prices', () {
      final err = FirebaseFunctionsException(
        code: 'failed-precondition',
        message: 'Prices changed since you added these items.',
        details: {
          'code': 'PRICE_CHANGED',
          'previousTotal': 179800,
          'total': 190000,
        },
      );
      final failure = ErrorHandler.handle(err);
      expect(failure, isA<ServerFailure>());
      expect(
        failure.message,
        'The price changed while you were checking out '
        '(was 1798 EGP, now 1900 EGP). Please review your order before confirming.',
      );
    });
  });
}
