import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/helper/secure_storage_helper.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';

class StorageKeys {
  StorageKeys._();
  static const token = 'token';
  static const userData = 'user_data';
}

abstract class AuthLocalDataSource {
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> clearToken();
  Future<void> saveUser(UserEntity user);
  Future<UserEntity?> getUser();
  Future<void> clearUser();
}

@LazySingleton(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  @override
  Future<void> saveToken(String token) =>
      SecureStorageHelper.saveData(key: StorageKeys.token, value: token);

  @override
  Future<String?> getToken() =>
      SecureStorageHelper.getData(key: StorageKeys.token);

  @override
  Future<void> clearToken() =>
      SecureStorageHelper.removeData(key: StorageKeys.token);

  @override
  Future<void> saveUser(UserEntity user) async {
    final map = {
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'role': user.role,
    };
    await SecureStorageHelper.saveData(
      key: StorageKeys.userData,
      value: jsonEncode(map),
    );
  }

  @override
  Future<UserEntity?> getUser() async {
    final jsonStr = await SecureStorageHelper.getData(key: StorageKeys.userData);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return UserEntity(
        name: map['name'] as String?,
        email: map['email'] as String?,
        phone: map['phone'] as String?,
        role: map['role'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearUser() =>
      SecureStorageHelper.removeData(key: StorageKeys.userData);
}
