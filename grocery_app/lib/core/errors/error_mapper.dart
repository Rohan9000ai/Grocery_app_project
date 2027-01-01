import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../utils/logger.dart';
import 'app_exception.dart';
import 'failure.dart';

// Turns any error (Firebase or ours) into a friendly message.
// Users never see raw errors like "[firebase_auth/invalid-credential]".
class ErrorMapper {
  ErrorMapper._();

  static Failure toFailure(Object error) => Failure(toMessage(error));

  static String toMessage(Object error) {
    // Our own errors already carry a message that is safe to show.
    if (error is AppException) return error.message;

    // FirebaseAuthException is a kind of FirebaseException,
    // so it must be checked first.
    if (error is FirebaseAuthException) return _authMessage(error.code);
    if (error is FirebaseException) return _firebaseMessage(error.code);

    if (error is TimeoutException) {
      return 'This is taking too long. Please check your internet and try again.';
    }

    Logger.error('Unknown error', error);
    return 'Something went wrong. Please try again.';
  }

  // Login, signup and password reset problems.
  static String _authMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'This email is already registered. Try logging in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters with letters and numbers.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'requires-recent-login':
        return 'For your safety, please log in again and retry.';
      case 'operation-not-allowed':
        return 'Email sign-in is not turned on for this app yet.';
      // Security: one message for "no such user" and "wrong password",
      // so attackers cannot find out which emails are registered.
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      default:
        Logger.error('Unmapped auth error code: $code');
        return 'Something went wrong with your account. Please try again.';
    }
  }

  // Firestore (database) problems.
  static String _firebaseMessage(String code) {
    switch (code) {
      case 'permission-denied':
      case 'unauthorized':
        return 'You do not have permission to do that.';
      case 'unauthenticated':
        return 'Please log in again.';
      case 'unavailable':
      case 'network-request-failed':
        return 'Network problem. Check your internet and try again.';
      case 'deadline-exceeded':
        return 'The request took too long. Please try again.';
      case 'not-found':
      case 'object-not-found':
        return 'We could not find what you asked for.';
      case 'already-exists':
        return 'That already exists.';
      case 'aborted':
        return 'Something changed at the same time. Please try again.';
      case 'resource-exhausted':
        return 'Too many requests right now. Please try again in a moment.';
      case 'failed-precondition':
        // Usually a missing Firestore index. The real reason is in the log.
        Logger.error('Firestore failed-precondition (missing index?)');
        return 'This action is not available right now. Please try again later.';
      case 'cancelled':
        return 'The action was cancelled.';
      default:
        Logger.error('Unmapped Firebase error code: $code');
        return 'Something went wrong. Please try again.';
    }
  }
}