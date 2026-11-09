class RegisterRequestEntity {
  String name;
  String email;
  String password;
  String rePassword;
  int phone;
  RegisterRequestEntity({
    required this.name,
    required this.email,
    required this.password,
    required this.rePassword,
    required this.phone,
  });
}
