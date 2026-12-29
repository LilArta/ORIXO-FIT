import 'package:go_router/go_router.dart';

import '../../features/auth/auth_screen.dart';
import '../../features/dashboard/dashboard_shell.dart';
import '../../features/language/language_picker_screen.dart';
import '../../features/onboarding/intro_carousel_screen.dart';
import '../../features/onboarding/profile_setup_screen.dart';
import '../../features/onboarding/system_awakening_screen.dart';
import '../state/app_controller.dart';

GoRouter buildAppRouter(OrixoAppController controller) {
  String initialLocation = '/language';
  if (controller.isAuthenticated) {
    initialLocation =
        controller.isOnboardingComplete ? '/dashboard' : '/profile-setup';
  } else if (controller.languageChosen) {
    initialLocation = controller.introSeen ? '/auth' : '/intro';
  }

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/language',
        builder: (context, state) => LanguagePickerScreen(controller: controller),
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
      GoRoute(
        path: '/awakening',
        builder: (context, state) => SystemAwakeningScreen(controller: controller),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => DashboardShell(controller: controller),
      ),
    ],
  );
}
