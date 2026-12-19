import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_store/core/helper/secure_storage_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  final fakeStorage = <String, String>{};
  bool shouldThrowPlatformException = false;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (
          MethodCall call,
        ) async {
          if (shouldThrowPlatformException) {
            throw PlatformException(
              code: 'STORAGE_ERROR',
              message: 'Simulated secure storage error',
            );
          }

          switch (call.method) {
            case 'write':
              final args = call.arguments as Map<dynamic, dynamic>?;
              final key = args?['key'] as String?;
              final value = args?['value'] as String?;
              if (key != null && value != null) {
                fakeStorage[key] = value;
              }
              return null;

            case 'read':
              final args = call.arguments as Map<dynamic, dynamic>?;
              final key = args?['key'] as String?;
              return key != null ? fakeStorage[key] : null;

            case 'delete':
              final args = call.arguments as Map<dynamic, dynamic>?;
              final key = args?['key'] as String?;
              if (key != null) {
                fakeStorage.remove(key);
              }
              return null;

            case 'deleteAll':
              fakeStorage.clear();
              return null;

            default:
              return null;
          }
        });
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  setUp(() {
    fakeStorage.clear();
    shouldThrowPlatformException = false;
  });

  group('SecureStorageHelper', () {
    test('saveData stores value and getData retrieves it', () async {
      await SecureStorageHelper.saveData(key: 'token', value: 'abc123');

      final result = await SecureStorageHelper.getData(key: 'token');

      expect(result, 'abc123');
    });

    test('getData returns null for non-existent key', () async {
      final result = await SecureStorageHelper.getData(key: 'missing_key');

      expect(result, isNull);
    });

    test('removeData deletes only the target key', () async {
      await SecureStorageHelper.saveData(key: 'token', value: 'abc123');
      await SecureStorageHelper.saveData(key: 'isLoggedIn', value: 'true');

      await SecureStorageHelper.removeData(key: 'token');

      expect(await SecureStorageHelper.getData(key: 'token'), isNull);
      expect(await SecureStorageHelper.getData(key: 'isLoggedIn'), 'true');
    });

    test('clearAll removes all stored entries', () async {
      await SecureStorageHelper.saveData(key: 'token', value: 'abc123');
      await SecureStorageHelper.saveData(key: 'isLoggedIn', value: 'true');

      await SecureStorageHelper.clearAll();

      expect(await SecureStorageHelper.getData(key: 'token'), isNull);
      expect(await SecureStorageHelper.getData(key: 'isLoggedIn'), isNull);
    });

    test('handles exceptions gracefully without rethrowing', () async {
      shouldThrowPlatformException = true;

      await expectLater(
        SecureStorageHelper.saveData(key: 'token', value: 'abc123'),
        completes,
      );
      await expectLater(
        SecureStorageHelper.removeData(key: 'token'),
        completes,
      );
      await expectLater(SecureStorageHelper.clearAll(), completes);

      final readResult = await SecureStorageHelper.getData(key: 'token');
      expect(readResult, isNull);
    });
  });
}
