import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/categories/presentation/pages/add_edit_category_page.dart';
import '../../features/admin/shell/pages/admin_shell_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/customer/shell/pages/customer_shell_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/splash/presentation/providers/splash_provider.dart';
import 'route_guards.dart';
import 'route_names.dart';
import '../../features/admin/products/presentation/pages/admin_add_item_page.dart';

// The router is a provider, so it can read the login state.
final routerProvider = Provider<GoRouter>((ref) {
  // Whenever the login state (or the splash timer) changes, we "poke" the
  // router so it runs the guard again and moves the user if needed.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (previous, next) => refresh.value++);
  ref.listen(splashFinishedProvider, (previous, next) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refresh,

    // Runs before every navigation. The rules live in RouteGuards.
    redirect: (context, state) {
      return RouteGuards.redirect(
        auth: ref.read(authStateProvider),
        splashDone: ref.read(splashFinishedProvider).valueOrNull ?? false,
        location: state.matchedLocation,
      );
    },

    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.signup,
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: RouteNames.customerHome,
        builder: (context, state) => const CustomerShellPage(),
      ),
      GoRoute(
        path: RouteNames.adminHome,
        builder: (context, state) => const AdminShellPage(),
      ),

      // Admin category form. "new" must come BEFORE ":id",
      // otherwise "new" would be read as an id.
      GoRoute(
        path: RouteNames.adminCategoryNew,
        builder: (context, state) => const AddEditCategoryPage(),
      ),
      GoRoute(
        path: RouteNames.adminCategoryEdit,
        builder: (context, state) =>
            AddEditCategoryPage(categoryId: state.pathParameters['id']),
      ),
      GoRoute(
        path: RouteNames.adminItemNew,
        builder: (context, state) => const AdminAddItemPage(),
      ),
    ],
  );
});