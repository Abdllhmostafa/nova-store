import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nova_store/core/network/auth_queued_interceptor.dart';
import 'package:nova_store/core/network/dio_client.dart';

class MockAuthQueuedInterceptor extends Mock implements AuthQueuedInterceptor {}

void main() {
  late MockAuthQueuedInterceptor mockAuthInterceptor;
  late DioClient dioClient;

  setUp(() {
    mockAuthInterceptor = MockAuthQueuedInterceptor();
    dioClient = DioClient(mockAuthInterceptor);
  });

  group('DioClient', () {
    test('configures baseUrl, timeouts, and default headers properly', () {
      final options = dioClient.dio.options;

      expect(options.baseUrl, 'https://ecommerce.routemisr.com/api/v1/');
      expect(options.connectTimeout, const Duration(seconds: 10));
      expect(options.receiveTimeout, const Duration(seconds: 10));
      expect(options.headers['Content-Type'], 'application/json');
      expect(options.headers['Accept'], 'application/json');
    });

    test('attaches AuthQueuedInterceptor to dio interceptors', () {
      expect(dioClient.dio.interceptors, contains(mockAuthInterceptor));

      if (kDebugMode) {
        expect(
          dioClient.dio.interceptors.whereType<LogInterceptor>(),
          isNotEmpty,
        );
      }
    });
  });
}
