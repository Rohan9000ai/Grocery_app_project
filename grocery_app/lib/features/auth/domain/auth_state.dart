import '../../../data/models/user_model.dart';

// The 4 situations the app can be in. The router uses this to pick a screen.
enum AuthStatus {
  loading, // still checking who the user is
  loggedOut, // nobody is logged in
  customer, // logged in as a customer
  admin, // logged in as an admin
}

class AuthState {
  final AuthStatus status;
  final UserModel? user; // filled only when logged in

  const AuthState({required this.status, this.user});

  const AuthState.loading() : this(status: AuthStatus.loading);
  const AuthState.loggedOut() : this(status: AuthStatus.loggedOut);

  // Picks customer or admin from the user's role.
  factory AuthState.fromUser(UserModel user) {
    return AuthState(
      status: user.isAdmin ? AuthStatus.admin : AuthStatus.customer,
      user: user,
    );
  }
}