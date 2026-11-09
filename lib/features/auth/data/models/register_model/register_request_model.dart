import 'package:json_annotation/json_annotation.dart';

part 'register_request_model.g.dart';

@JsonSerializable()
class RegisterRequestModel {
  final String? name;
  final String? email;
  final String? password;
  final String? rePassword;
  final String? phone;

  RegisterRequestModel({
    required this.name,
    required this.email,
    required this.password,
    required this.rePassword,
    required this.phone,
  });

  Map<String, dynamic> toJson() => _$RegisterRequestModelToJson(this);
}
