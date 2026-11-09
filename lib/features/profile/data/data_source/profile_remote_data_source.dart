import 'package:nova_store/features/auth/data/models/login_models/user_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel?> updateProfile({
    required String name,
    String? email,
    String? phone,
  });

  /// بترجّع التوكن الجديد لو السيرفر بعته
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
