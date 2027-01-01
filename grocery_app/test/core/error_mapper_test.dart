import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/errors/app_exception.dart';
import 'package:grocery_app/core/errors/error_mapper.dart';

void main() {
  test('our own errors show their own message', () {
    expect(ErrorMapper.toMessage(const AppException('Image is too big.')), 'Image is too big.');
  });

  test('database permission error is friendly', () {
    final error = FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
    expect(ErrorMapper.toMessage(error), 'You do not have permission to do that.');
  });

  test('wrong password and unknown email give the SAME message', () {
    final wrongPassword = FirebaseAuthException(code: 'wrong-password');
    final unknownEmail = FirebaseAuthException(code: 'user-not-found');
    final badCredential = FirebaseAuthException(code: 'invalid-credential');

    final message = ErrorMapper.toMessage(wrongPassword);
    expect(message, 'Email or password is incorrect.');
    expect(ErrorMapper.toMessage(unknownEmail), message);
    expect(ErrorMapper.toMessage(badCredential), message);
  });

  test('unknown errors never leak technical details', () {
    expect(
      ErrorMapper.toMessage(StateError('secret internal detail')),
      'Something went wrong. Please try again.',
    );
  });
}