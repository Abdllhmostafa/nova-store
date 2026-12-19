import 'package:dart_either/dart_either.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart';

@injectable
class LogoutUseCase {
  final AuthRepo _authRepo;

  LogoutUseCase(this._authRepo);

  Future<Either<Failure, void>> call() => _authRepo.logout();
}

@injectable
class ForgotPasswordUseCase {
  final AuthRepo _authRepo;

  ForgotPasswordUseCase(this._authRepo);

  Future<Either<Failure, void>> call(String email) =>
      _authRepo.sendPasswordResetEmail(email);
}
