import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'user_repository.dart';

// Login, signup and logout. It joins two things:
// Firebase Authentication (the account) and Firestore (the profile).
class AuthRepository {
  final AuthService _authService;
  final UserRepository _userRepository;

  AuthRepository(this._authService, this._userRepository);

  // Emits the uid of the logged-in user, or null when logged out.
  Stream<String?> get uidChanges {
    return _authService.authStateChanges.map((user) => user?.uid);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    // 1. Create the account in Firebase Authentication.
    final user = await _authService.signUp(
      name: name,
      email: email,
      password: password,
    );

    // 2. Create the profile document users/{uid}.
    // The role is ALWAYS "customer". Nobody can sign up as an admin.
    try {
      await _userRepository.createUser(
        UserModel(
          id: user.uid,
          name: name.trim(),
          email: email.trim(),
          createdAt: DateTime.now(),
        ),
      );
    } catch (e) {
      // Rollback: no profile means a broken account, so remove it.
      await user.delete();
      rethrow;
    }
  }

  Future<void> login({required String email, required String password}) async {
    final user = await _authService.login(email: email, password: password);

    // Safety net: an account without a profile gets a customer profile.
    await _userRepository.createIfMissing(
      uid: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? email.trim(),
    );
  }

  Future<void> logout() => _authService.logout();

  Future<void> sendPasswordReset(String email) {
    return _authService.sendPasswordReset(email);
  }
}