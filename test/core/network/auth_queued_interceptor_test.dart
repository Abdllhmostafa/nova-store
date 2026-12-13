import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/network/auth_queued_interceptor.dart';

class MockTokenReader extends Mock implements TokenReader {}

class _FakeRequestInterceptorHandler extends RequestInterceptorHandler {
  final void Function(RequestOptions options) onNext;

  _FakeRequestInterceptorHandler({required this.onNext});

  @override
  void next(RequestOptions requestOptions) {
    onNext(requestOptions);
  }
}

void main() {
  late MockTokenReader mockTokenReader;
  late AuthQueuedInterceptor interceptor;

  setUp(() {
    mockTokenReader = MockTokenReader();
    interceptor = AuthQueuedInterceptor(mockTokenReader);
  });

  group('AuthQueuedInterceptor', () {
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
      verifyNoMoreInteractions(mockTokenReader);
    });
  });
}
