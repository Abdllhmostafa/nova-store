import 'package:injectable/injectable.dart';
import 'package:nova_store/core/services/app_service.dart';
import 'package:nova_store/features/auth/data/models/login_models/user_model.dart';
import 'package:nova_store/features/profile/data/data_source/profile_remote_data_source.dart';

@LazySingleton(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final AppService _service;
  ProfileRemoteDataSourceImpl(this._service);

  @override
  Future<UserModel?> updateProfile({
    required String name,
    String? email,
    String? phone,
  }) async {
    final response = await _service.updateMe({
      'name': name,
      'email': ?email,
      'phone': ?phone,
    });
    return response.user;
  }

  @override
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _service.changeMyPassword({
      'currentPassword': currentPassword,
      'password': newPassword,
      'rePassword': newPassword,
    });
    return response.token;
  }
}
