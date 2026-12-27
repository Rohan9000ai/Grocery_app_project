import '../../features/auth/domain/auth_state.dart';
import 'route_names.dart';

// The "security guard" of the router.
// It decides where the user is allowed to be, based on login status and role.
// It returns a path to redirect to, or null which means "stay here".
class RouteGuards {
  RouteGuards._();

  static String? redirect({
    required AuthState auth,
    required bool splashDone, // has the splash been shown long enough?
    required String location, // the path the user is trying to open
  }) {
    final onSplash = location == RouteNames.splash;
    final onPublicPage = location == RouteNames.login ||
        location == RouteNames.signup ||
        location == RouteNames.forgotPassword;

    // The splash screen is always shown for its minimum time first.
    if (!splashDone) return onSplash ? null : RouteNames.splash;

    switch (auth.status) {
      case AuthStatus.loading:
        // Still checking who the user is. The login and signup pages may
        // stay (their button shows a spinner). Everything else waits on splash.
        return (onSplash || onPublicPage) ? null : RouteNames.splash;

      case AuthStatus.loggedOut:
        // Not logged in: only the public pages are allowed.
        return onPublicPage ? null : RouteNames.login;

      case AuthStatus.customer:
        // A customer can only be inside the customer area.
        return location.startsWith(RouteNames.customerHome)
            ? null
            : RouteNames.customerHome;

      case AuthStatus.admin:
        // An admin can only be inside the admin area.
        return location.startsWith(RouteNames.adminHome)
            ? null
            : RouteNames.adminHome;
    }
  }
}