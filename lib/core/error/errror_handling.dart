import 'package:dio/dio.dart';
import 'package:nova_store/core/error/failure.dart';

class ErrorHandler {
  ErrorHandler._();

  static Failure handle(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return NetworkFailure();
        default:
          if (e.response?.statusCode == 401) return UnauthorizedFailure();
          final data = e.response?.data;
          if (data is Map && data['message'] != null) {
            return ServerFailure(data['message'].toString());
          }
          return ServerFailure('Something went wrong, please try again');
      }
    }
    return ServerFailure('Unexpected error');
  }
}
