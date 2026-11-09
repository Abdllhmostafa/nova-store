abstract class AuthState {}

class InitialState extends AuthState {}

class SuccessState extends AuthState {
  String message;
  SuccessState({required this.message});
}

class LoadingState extends AuthState {}

class ErrorState extends AuthState {
  String errorMessage;
  ErrorState({required this.errorMessage});
}
