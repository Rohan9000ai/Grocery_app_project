import 'package:go_router/go_router.dart';

import '../../features/customer/home/presentation/pages/home_page.dart';
import 'route_names.dart';

// The router decides which screen opens for which path.
// On Day 2 we will add login/signup and role-based redirects here.
final GoRouter appRouter = GoRouter(
  initialLocation: RouteNames.home,
  routes: [
    GoRoute(
      path: RouteNames.home,
      builder: (context, state) => const HomePage(),
    ),
  ],
);