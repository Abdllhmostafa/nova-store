import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/network/auth_queued_interceptor.dart';
import 'package:nova_store/core/network/session_expiry_notifier.dart';

class MockTokenReader extends Mock implements TokenReader {}

class MockSessionExpiryNotifier extends Mock implements SessionExpiryNotifier {}

class _FakeRequestInterceptorHandler extends RequestInterceptorHandler {
  final void Function(RequestOptions options) onNext;

  _FakeRequestInterceptorHandler({required this.onNext});

  @override
  void next(RequestOptions requestOptions) {
    onNext(requestOptions);
  }
}

class _FakeErrorInterceptorHandler extends ErrorInterceptorHandler {
  final void Function(DioException error) onNext;

  _FakeErrorInterceptorHandler({required this.onNext});

  @override
  void next(DioException err) {
    onNext(err);
  }
}

void main() {
  late MockTokenReader mockTokenReader;
  late MockSessionExpiryNotifier mockSessionExpiryNotifier;
  late AuthQueuedInterceptor interceptor;

  setUp(() {
    mockTokenReader = MockTokenReader();
    mockSessionExpiryNotifier = MockSessionExpiryNotifier();
    when(
      () => mockSessionExpiryNotifier.notifySessionExpired(),
    ).thenReturn(null);
    interceptor = AuthQueuedInterceptor(
      mockTokenReader,
      mockSessionExpiryNotifier,
    );
  });

  group('AuthQueuedInterceptor - onRequest', () {
    test('adds token header and calls next when token exists', () async {
      const token = 'my_secret_token_123';
      final requestOptions = RequestOptions(path: '/cart');
      when(() => mockTokenReader.readToken()).thenAnswer((_) async => token);

      RequestOptions? capturedOptions;
      final handler = _FakeRequestInterceptorHandler(
        onNext: (options) => capturedOptions = options,
      );

      await interceptor.onRequest(requestOptions, handler);

      expect(capturedOptions, isNotNull);
      expect(capturedOptions!.headers['token'], token);
      verify(() => mockTokenReader.readToken()).called(1);
      verifyNever(() => mockSessionExpiryNotifier.notifySessionExpired());
      verifyNoMoreInteractions(mockTokenReader);
    });

    test('does not add token header when token is null', () async {
      final requestOptions = RequestOptions(path: '/products');
      when(() => mockTokenReader.readToken()).thenAnswer((_) async => null);

      RequestOptions? capturedOptions;
      final handler = _FakeRequestInterceptorHandler(
        onNext: (options) => capturedOptions = options,
      );

      await interceptor.onRequest(requestOptions, handler);

      expect(capturedOptions, isNotNull);
      expect(capturedOptions!.headers.containsKey('token'), isFalse);
      verify(() => mockTokenReader.readToken()).called(1);
      verifyNever(() => mockSessionExpiryNotifier.notifySessionExpired());
      verifyNoMoreInteractions(mockTokenReader);
    });

    test('does not add token header when token is empty', () async {
      final requestOptions = RequestOptions(path: '/products');
      when(() => mockTokenReader.readToken()).thenAnswer((_) async => '');

      RequestOptions? capturedOptions;
      final handler = _FakeRequestInterceptorHandler(
        onNext: (options) => capturedOptions = options,
      );

      await interceptor.onRequest(requestOptions, handler);

      expect(capturedOptions, isNotNull);
      expect(capturedOptions!.headers.containsKey('token'), isFalse);
      verify(() => mockTokenReader.readToken()).called(1);
      verifyNever(() => mockSessionExpiryNotifier.notifySessionExpired());
      verifyNoMoreInteractions(mockTokenReader);
    });
  });

  group('AuthQueuedInterceptor - onError', () {
    test(
      'notifies session expired and forwards error on 401 with token header',
      () {
        final requestOptions = RequestOptions(
          path: '/cart',
          headers: {'token': 'expired_token'},
        );
        final dioError = DioException(
          requestOptions: requestOptions,
          response: Response(requestOptions: requestOptions, statusCode: 401),
        );

        DioException? forwardedError;
        final handler = _FakeErrorInterceptorHandler(
          onNext: (err) => forwardedError = err,
        );

        interceptor.onError(dioError, handler);

        verify(
          () => mockSessionExpiryNotifier.notifySessionExpired(),
        ).called(1);
        expect(forwardedError, same(dioError));
      },
    );

    test('does not notify session expired on 401 for auth/signin', () {
      final requestOptions = RequestOptions(
        path: '/auth/signin',
        headers: {'token': 'some_token'},
      );
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );

      DioException? forwardedError;
      final handler = _FakeErrorInterceptorHandler(
        onNext: (err) => forwardedError = err,
      );

      interceptor.onError(dioError, handler);

      verifyNever(() => mockSessionExpiryNotifier.notifySessionExpired());
      expect(forwardedError, same(dioError));
    });

    test('does not notify session expired on 401 without token header', () {
      final requestOptions = RequestOptions(path: '/products');
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );

      DioException? forwardedError;
      final handler = _FakeErrorInterceptorHandler(
        onNext: (err) => forwardedError = err,
      );

      interceptor.onError(dioError, handler);

      verifyNever(() => mockSessionExpiryNotifier.notifySessionExpired());
      expect(forwardedError, same(dioError));
    });

    test('does not notify session expired on non-401 error', () {
      final requestOptions = RequestOptions(
        path: '/cart',
        headers: {'token': 'valid_token'},
      );
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 500),
      );

      DioException? forwardedError;
      final handler = _FakeErrorInterceptorHandler(
        onNext: (err) => forwardedError = err,
      );

      interceptor.onError(dioError, handler);

      verifyNever(() => mockSessionExpiryNotifier.notifySessionExpired());
      expect(forwardedError, same(dioError));
    });
  });
}
