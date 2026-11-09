import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart';

@injectable
class RegisterUseCase {
  final AuthRepo _authRepo;

  RegisterUseCase(this._authRepo);

  Future<Either<Failure, UserEntity>> call(
    RegisterRequestEntity registerRequest,
  ) async {
    return await _authRepo.register(registerRequest);
  }
}
