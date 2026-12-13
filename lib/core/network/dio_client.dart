import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/network/auth_queued_interceptor.dart';

@lazySingleton
class DioClient {
  late final Dio dio;

  DioClient(AuthQueuedInterceptor authInterceptor) {
    dio = Dio(
      BaseOptions(
        baseUrl: "https://ecommerce.routemisr.com/api/v1/",
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // لازم قبل الـ LogInterceptor عشان الـ header يظهر في الـ log
    dio.interceptors.add(authInterceptor);

    // بيطبع الباسورد والـ token، فمنه في الـ debug بس
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestBody: true,
          responseBody: true,
          error: true,
        ),
      );
    }
  }
}
