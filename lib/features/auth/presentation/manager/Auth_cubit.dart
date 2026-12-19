import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/usecase/login_use_case.dart';
import 'package:nova_store/features/auth/domain/usecase/logout_use_case.dart';
import 'package:nova_store/features/auth/domain/usecase/register_use_case.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._loginUseCase,
    this._registerUseCase,
    this._logoutUseCase,
    this._forgotPasswordUseCase,
  ) : super(InitialState());

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final ForgotPasswordUseCase _forgotPasswordUseCase;

  Future<void> login(String email, String password) async {
    emit(LoadingState());
    final result = await _loginUseCase.call(email: email, password: password);
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) {
        emit(ErrorState(errorMessage: failure.message));
      },
      ifRight: (user) {
        emit(SuccessState(message: 'Welcome back, ${user.name ?? user.email ?? ''}'));
      },
    );
  }

  Future<void> register(RegisterRequestEntity registerRequest) async {
    emit(LoadingState());
    final result = await _registerUseCase.call(registerRequest);
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) {
        emit(ErrorState(errorMessage: failure.message));
      },
      ifRight: (user) {
        emit(SuccessState(message: 'Welcome, ${user.name ?? user.email ?? ''}!'));
      },
    );
  }

  Future<void> sendPasswordReset(String email) async {
    emit(LoadingState());
    final result = await _forgotPasswordUseCase.call(email.trim());
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) {
        emit(ErrorState(errorMessage: failure.message));
      },
      ifRight: (_) {
        emit(
          PasswordResetSentState(
            message: 'Password reset link sent to ${email.trim()}',
          ),
        );
      },
    );
  }

  Future<void> logout() async {
    final result = await _logoutUseCase.call();
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) {
        emit(ErrorState(errorMessage: failure.message));
      },
      ifRight: (_) {
        emit(InitialState());
      },
    );
  }
}
