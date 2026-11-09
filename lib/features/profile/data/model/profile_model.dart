import 'package:nova_store/features/auth/data/models/login_models/user_model.dart';

class UpdateProfileResponseModel {
  final UserModel? user;
  UpdateProfileResponseModel({this.user});

  factory UpdateProfileResponseModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    return UpdateProfileResponseModel(
      user: user is Map<String, dynamic> ? UserModel.fromJson(user) : null,
    );
  }
}

class ChangePasswordResponseModel {
  final String? token;
  ChangePasswordResponseModel({this.token});

  factory ChangePasswordResponseModel.fromJson(Map<String, dynamic> json) =>
      ChangePasswordResponseModel(token: json['token']?.toString());
}
