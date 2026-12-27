import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/routes/route_guards.dart';
import 'package:grocery_app/core/routes/route_names.dart';
import 'package:grocery_app/data/models/user_model.dart';
import 'package:grocery_app/features/auth/domain/auth_state.dart';

// Checks the guard rules without any Firebase or screens.
void main() {
  final customer = AuthState.fromUser(
    UserModel(id: 'u1', name: 'Julia', email: 'j@x.com', createdAt: DateTime(2026)),
  );
  final admin = AuthState.fromUser(
    UserModel(
      id: 'u2',
      name: 'Olivia',
      email: 'o@x.com',
      role: UserModel.roleAdmin,
      createdAt: DateTime(2026),
    ),
  );

  String? check(AuthState auth, String location, {bool splashDone = true}) {
    return RouteGuards.redirect(
      auth: auth,
      splashDone: splashDone,
      location: location,
    );
  }

  test('logged out user is sent to login', () {
    expect(check(const AuthState.loggedOut(), RouteNames.customerHome), RouteNames.login);
    expect(check(const AuthState.loggedOut(), RouteNames.login), isNull);
    expect(check(const AuthState.loggedOut(), RouteNames.signup), isNull);
  });

  test('customer always lands in the customer area', () {
    expect(check(customer, RouteNames.login), RouteNames.customerHome);
    expect(check(customer, RouteNames.adminHome), RouteNames.customerHome);
    expect(check(customer, RouteNames.customerHome), isNull);
  });

  test('admin always lands in the admin area', () {
    expect(check(admin, RouteNames.login), RouteNames.adminHome);
    expect(check(admin, RouteNames.customerHome), RouteNames.adminHome);
    expect(check(admin, RouteNames.adminHome), isNull);
  });

  test('while loading, login page stays and other pages wait on splash', () {
    expect(check(const AuthState.loading(), RouteNames.signup), isNull);
    expect(check(const AuthState.loading(), RouteNames.splash), isNull);
    expect(check(const AuthState.loading(), RouteNames.customerHome), RouteNames.splash);
  });

  test('splash is shown first until its time is over', () {
    expect(check(customer, RouteNames.login, splashDone: false), RouteNames.splash);
    expect(check(customer, RouteNames.splash, splashDone: false), isNull);
  });
}