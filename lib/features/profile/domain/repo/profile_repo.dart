import 'package:dart_either/dart_either.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';

abstract class ProfileRepo {
  /// null = مش مسجل دخول
  Future<UserEntity?> getProfile();

  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? email,
    String? phone,
  });

  Future<Either<Failure, bool>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
