import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/network/dio_client.dart';
import 'package:nova_store/core/services/app_service.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  Dio dio(DioClient dioClient) => dioClient.dio;

  @lazySingleton
  AppService authApiService(Dio dio) => AppService(dio);
}
