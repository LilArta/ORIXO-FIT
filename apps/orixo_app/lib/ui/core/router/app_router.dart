import 'package:go_router/go_router.dart';

import '../../features/admin/admin_panel_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/auth/suspended_screen.dart';
import '../../features/dashboard/dashboard_shell.dart';
import '../../features/onboarding/intro_carousel_screen.dart';
import '../../features/onboarding/launch_screen.dart';
import '../../features/onboarding/profile_setup_screen.dart';
import '../state/app_controller.dart';

GoRouter buildAppRouter(OrixoAppController controller) {
  String resolveHomeLocation() {
    if (controller.isCurrentUserSuspended) return '/suspended';
    if (controller.isAuthenticated) {
      return controller.isOnboardingComplete ? '/dashboard' : '/profile-setup';
    }
    if (!controller.launchSeen) return '/launch';
    return controller.introSeen ? '/auth' : '/intro';
  }

  return GoRouter(
    initialLocation: resolveHomeLocation(),
    refreshListenable: controller,
    redirect: (context, state) {
      final path = state.matchedLocation;

      // Owner Admin Console is always accessible directly
      if (path == '/admin') return null;

      // 1. Live Suspension Lock: suspended user CANNOT access any app route
      if (controller.isCurrentUserSuspended) {
        return path == '/suspended' ? null : '/suspended';
      }
      if (path == '/suspended' && !controller.isCurrentUserSuspended) {
        return resolveHomeLocation();
      }

      // 2. Live Profile Reset: if Admin resets user's profile form, immediately
      //    redirect them from /dashboard back to /profile-setup to edit it!
      if (controller.isAuthenticated &&
          !controller.isOnboardingComplete &&
          path == '/dashboard') {
        return '/profile-setup';
      }

      // 3. If user was deleted by Admin while inside app, send back to /auth
      if (!controller.isAuthenticated &&
          (path == '/dashboard' || path == '/profile-setup')) {
        return '/auth';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => resolveHomeLocation(),
      ),
      GoRoute(
        path: '/launch',
        builder: (context, state) => LaunchScreen(controller: controller),
      ),
      GoRoute(
        path: '/intro',
        builder: (context, state) => IntroCarouselScreen(controller: controller),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => AuthScreen(controller: controller),
      ),
      GoRoute(
        path: '/suspended',
        builder: (context, state) => SuspendedScreen(controller: controller),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => ProfileSetupScreen(controller: controller),
      ),
      GoRoute(
        path: '/awakening',
        redirect: (context, state) => '/dashboard',
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => DashboardShell(controller: controller),
      ),
      // Dedicated Owner Admin Console
      GoRoute(
        path: '/admin',
        builder: (context, state) => AdminPanelScreen(controller: controller),
      ),
    ],
  );
}
