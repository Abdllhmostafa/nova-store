import 'package:nova_store/features/auth/domain/entity/user_entity.dart';

abstract class ProfileRemoteDataSource {
  Future<UserEntity?> getProfile();

  Future<UserEntity> updateProfile({
    required String name,
    String? email,
    String? phone,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
