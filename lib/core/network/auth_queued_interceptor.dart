import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/helper/secure_storage_helper.dart';
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart';

abstract class TokenReader {
  Future<String?> readToken();
}

@LazySingleton(as: TokenReader)
class SecureStorageTokenReader implements TokenReader {
  @override
  Future<String?> readToken() {
    return SecureStorageHelper.getData(key: StorageKeys.token);
  }
}

@lazySingleton
class AuthQueuedInterceptor extends QueuedInterceptor {
  final TokenReader _tokenReader;

  AuthQueuedInterceptor(this._tokenReader);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenReader.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['token'] = token;
    }
    handler.next(options);
  }
}
