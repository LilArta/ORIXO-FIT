import 'package:go_router/go_router.dart';

import '../../features/auth/auth_screen.dart';
import '../../features/dashboard/dashboard_shell.dart';
import '../../features/onboarding/intro_carousel_screen.dart';
import '../../features/onboarding/profile_setup_screen.dart';
import '../state/app_controller.dart';

GoRouter buildAppRouter(OrixoAppController controller) {
  String initialLocation = '/intro';
  if (controller.isAuthenticated) {
    initialLocation =
        controller.isOnboardingComplete ? '/dashboard' : '/profile-setup';
  } else if (controller.introSeen) {
    initialLocation = '/auth';
  }

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => initialLocation,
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
        path: '/profile-setup',
        builder: (context, state) => ProfileSetupScreen(controller: controller),
      ),
      // System Awakening screen removed — gender 3D assets pre-cache silently in background
      GoRoute(
        path: '/awakening',
        redirect: (context, state) => '/dashboard',
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => DashboardShell(controller: controller),
      ),
    ],
  );
}
