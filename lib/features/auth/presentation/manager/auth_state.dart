abstract class AuthState {}

class InitialState extends AuthState {}

class SuccessState extends AuthState {
  final String message;
  SuccessState({required this.message});
}

class PasswordResetSentState extends AuthState {
  final String message;
  PasswordResetSentState({required this.message});
}

class LoadingState extends AuthState {}

class ErrorState extends AuthState {
  final String errorMessage;
  ErrorState({required this.errorMessage});
}
