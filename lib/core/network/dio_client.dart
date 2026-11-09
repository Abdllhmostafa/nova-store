import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/helper/secure_storage_helper.dart';
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart';

@lazySingleton
class DioClient {
  late final Dio dio;

  DioClient() {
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
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageHelper.getData(
            key: StorageKeys.token,
          );
          if (token != null && token.isNotEmpty) {
            options.headers['token'] = token;
          }
          handler.next(options);
        },
      ),
    );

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
