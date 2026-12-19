import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';

abstract class AuthRemoteDataSource {
  Future<UserEntity> login({required String email, required String password});

  Future<UserEntity> register(RegisterRequestEntity request);

  Future<void> logout();

  Future<void> sendPasswordResetEmail(String email);

  UserEntity? get currentUser;

  Stream<UserEntity?> get authStateChanges;
}
