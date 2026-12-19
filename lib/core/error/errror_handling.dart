import 'package:firebase_auth/firebase_auth.dart';
import 'package:nova_store/core/error/failure.dart';

class ErrorHandler {
  ErrorHandler._();

  static Failure handle(Object e) {
    if (e is Failure) return e;

    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return ServerFailure('Invalid email or password');
        case 'email-already-in-use':
          return ServerFailure('An account already exists with this email');
        case 'invalid-email':
          return ServerFailure('Please enter a valid email address');
        case 'weak-password':
          return ServerFailure('Password is too weak (at least 6 characters)');
        case 'user-disabled':
          return ServerFailure('This account has been disabled');
        case 'too-many-requests':
          return ServerFailure('Too many attempts, please try again later');
        case 'network-request-failed':
          return NetworkFailure();
        case 'requires-recent-login':
          return ServerFailure(
            'For security, please sign in again before performing this action',
          );
        case 'operation-not-allowed':
          return ServerFailure('Email/Password sign-in is not enabled');
        default:
          return ServerFailure(
            e.message ?? 'Authentication failed, please try again',
          );
      }
    }

    if (e is FirebaseException) {
      switch (e.code) {
        case 'unauthenticated':
          return UnauthorizedFailure();
        case 'permission-denied':
          return ServerFailure('You do not have permission to access this data');
        case 'unavailable':
        case 'deadline-exceeded':
          return NetworkFailure();
        case 'not-found':
          return ServerFailure('Requested data was not found');
        default:
          return ServerFailure(
            e.message ?? 'Something went wrong, please try again',
          );
      }
    }

    return ServerFailure('Unexpected error, please try again');
  }
}
