abstract class Failure {
  final String message;
  Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  NetworkFailure([super.message = 'Please check your internet connection']);
}

class UnauthorizedFailure extends Failure {
  UnauthorizedFailure([super.message = 'Please login first']);
}
