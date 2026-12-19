import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageHelper {
  SecureStorageHelper._();

  static const _secureStorage = FlutterSecureStorage();

  static Future<void> saveData({
    required String key,
    required String value,
  }) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage saveData error for key "$key": $e');
      }
    }
  }

  static Future<String?> getData({required String key}) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage getData error for key "$key": $e');
      }
      return null;
    }
  }

  static Future<void> removeData({required String key}) async {
    try {
      await _secureStorage.delete(key: key);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage removeData error for key "$key": $e');
      }
    }
  }

  static Future<void> clearAll() async {
    try {
      await _secureStorage.deleteAll();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage clearAll error: $e');
      }
    }
  }
}
