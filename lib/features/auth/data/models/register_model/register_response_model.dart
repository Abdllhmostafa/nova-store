import 'package:json_annotation/json_annotation.dart';
import 'package:nova_store/features/auth/data/models/login_models/user_model.dart';

part 'register_response_model.g.dart';

@JsonSerializable()
class RegisterResponseModel {
  @JsonKey(name: 'message')
  final String? message;

  @JsonKey(name: 'user')
  final UserModel? user;

  @JsonKey(name: 'token')
  final String? token;

  RegisterResponseModel({this.message, this.user, this.token});

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterResponseModelToJson(this);
}
