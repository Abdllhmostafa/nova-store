import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/errror_handling.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/profile/data/data_source/profile_remote_data_source.dart';
import 'package:nova_store/features/profile/domain/repo/profile_repo.dart';

@LazySingleton(as: ProfileRepo)
class ProfileRepoImpl implements ProfileRepo {
  final ProfileRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  ProfileRepoImpl(this._remote, this._local);

  @override
  Future<UserEntity?> getProfile() async {
    final token = await _local.getToken();
    if (token == null || token.isEmpty) return null;
    return await _local.getUser() ?? const UserEntity();
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? email,
    String? phone,
  }) async {
    try {
      final user = await _remote.updateProfile(
        name: name,
        email: email,
        phone: phone,
      );
      final current = await _local.getUser();
      final updated = UserEntity(
        name: user?.name ?? name,
        email: user?.email ?? email ?? current?.email ?? '',
        role: user?.role ?? current?.role ?? '',
        phone: phone ?? current?.phone,
      );
      await _local.saveUser(updated);
      return Right(updated);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<Failure, bool>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final token = await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (token != null && token.isNotEmpty) await _local.saveToken(token);
      return Right(true);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }
}
