import 'package:firebase_auth/firebase_auth.dart';

// Thin wrapper around Firebase Authentication.
// Errors are not caught here. Providers catch them and use ErrorMapper.
class AuthService {
  final FirebaseAuth _auth;

  AuthService(this._auth);

  // Emits a user when logged in, and null when logged out.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user!.updateDisplayName(name.trim());
    return credential.user!;
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<void> logout() => _auth.signOut();

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  // Reads the secure "admin" claim from the user's login token.
  // The claim can only be set by our Cloud Function, never by the app.
  // forceRefresh: true downloads a fresh token (used after a role change).
  Future<bool> isAdmin({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final token = await user.getIdTokenResult(forceRefresh);
    return token.claims?['admin'] == true;
  }
}