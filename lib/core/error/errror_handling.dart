import 'package:cloud_functions/cloud_functions.dart';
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

    if (e is FirebaseFunctionsException) {
      final details = e.details;
      final detailCode = details is Map ? details['code'] : null;

      if (detailCode == 'EMPTY_CART') {
        return ServerFailure(e.message ?? 'Your cart is empty.');
      }
      if (detailCode == 'INSUFFICIENT_STOCK') {
        return ServerFailure(
          e.message ?? 'Insufficient stock for one or more items.',
        );
      }
      if (detailCode == 'PRICE_CHANGED') {
        final previous = details is Map ? details['previousTotal'] : null;
        final current = details is Map ? details['total'] : null;
        return ServerFailure(
          'The price changed while you were checking out'
          '${previous is int && current is int ? ' (was ${previous ~/ 100} EGP, now ${current ~/ 100} EGP)' : ''}.'
          ' Please review your order before confirming.',
        );
      }

      switch (e.code) {
        case 'unauthenticated':
          return UnauthorizedFailure();
        case 'invalid-argument':
          return ServerFailure(e.message ?? 'Please check your order details.');
        case 'failed-precondition':
          return ServerFailure(
            e.message ?? 'Unable to place order with the current cart.',
          );
        case 'resource-exhausted':
          return ServerFailure(
            e.message ?? 'Insufficient stock for one or more items.',
          );
        case 'permission-denied':
          return ServerFailure('You do not have permission to perform this action');
        case 'unavailable':
        case 'deadline-exceeded':
          return NetworkFailure();
        default:
          return ServerFailure(
            e.message ?? 'Something went wrong, please try again',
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
