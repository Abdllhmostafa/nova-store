import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/profile/domain/repo/profile_repo.dart';

@injectable
class GetProfileUseCase {
  final ProfileRepo _repo;
  GetProfileUseCase(this._repo);
  Future<UserEntity?> call() => _repo.getProfile();
}

@injectable
class UpdateProfileUseCase {
  final ProfileRepo _repo;
  UpdateProfileUseCase(this._repo);
  Future<Either<Failure, UserEntity>> call({
    required String name,
    String? email,
    String? phone,
  }) => _repo.updateProfile(name: name, email: email, phone: phone);
}

@injectable
class ChangePasswordUseCase {
  final ProfileRepo _repo;
  ChangePasswordUseCase(this._repo);
  Future<Either<Failure, bool>> call({
    required String currentPassword,
    required String newPassword,
  }) => _repo.changePassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );
}
