import 'package:dart_either/dart_either.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart'; // استيراد الـ Entity

abstract class AuthRepo {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  // بنستقبل الـ Request Entity بالكامل بدل الفرديات
  Future<Either<Failure, UserEntity>> register(
    RegisterRequestEntity registerRequest,
  );
}
