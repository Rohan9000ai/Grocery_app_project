import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../utils/logger.dart';
import 'app_exception.dart';
import 'failure.dart';

// Turns any error (Firebase or ours) into a friendly message.
// Users never see raw errors like "[firebase_auth/invalid-credential]".
class ErrorMapper {
  ErrorMapper._();

  static Failure toFailure(Object error) => Failure(toMessage(error));

  static String toMessage(Object error) {
    if (error is AppException) return error.message;

    // FirebaseAuthException is a kind of FirebaseException,
    // so it must be checked first.
    if (error is FirebaseAuthException) return _authMessage(error.code);
    if (error is FirebaseException) return _firebaseMessage(error.code);

    Logger.error('Unknown error', error);
    return 'Something went wrong. Please try again.';
  }

  static String _authMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'This email is already registered. Try logging in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection.';
      // Security: one message for "no such user" and "wrong password",
      // so attackers cannot find out which emails are registered.
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      default:
        return 'Could not sign you in. Please try again.';
    }
  }

  static String _firebaseMessage(String code) {
    switch (code) {
      case 'permission-denied':
      case 'unauthorized':
        return 'You do not have permission to do that.';
      case 'unavailable':
      case 'network-request-failed':
        return 'Network problem. Check your internet and try again.';
      case 'not-found':
      case 'object-not-found':
        return 'We could not find what you asked for.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}