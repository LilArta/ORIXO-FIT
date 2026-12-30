import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/widgets/orixo_motion.dart';

/// Full-screen Access Blocked / Suspended Screen:
/// Shown LIVE the instant an Admin suspends a user's phone number, blocking
/// access to the entire app/website until the Admin unsuspends the account
/// (or the user signs out to switch accounts).
class SuspendedScreen extends StatelessWidget {
  const SuspendedScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  Widget build(BuildContext context) {
    final safe = OrixoSafeMetrics.of(context);
    final phone = controller.user?.phoneE164 ?? '';

    return Scaffold(
      backgroundColor: OrixoColors.bgObsidian,
      body: CalorieRaysBackground(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            safe.top + 20,
            24,
            safe.bottom + 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: TactileCarbonCard(
                padding: const EdgeInsets.all(26),
                borderRadius: 28,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0x24FF4D4D),
                          border: Border.all(
                            color: const Color(0x88FF6B6B),
                            width: 1.6,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x38FF4D4D),
                              blurRadius: 22,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: OrixoIcon(
                            Icons.gpp_bad_rounded,
                            size: 34,
                            color: Color(0xFFFF6B6B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'دسترسی شما مسدود شده است',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: OrixoColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'حساب کاربری شما توسط مدیریت سیستم معلق (Suspend) شده است و تا زمان رفع مسدودیت امکان استفاده از وب‌سایت و اپلیکیشن وجود ندارد.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.65,
                        color: OrixoColors.textMuted,
                      ),
                    ),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0D08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x44FF6B6B)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const OrixoIcon(
                              Icons.phone_iphone_rounded,
                              size: 16,
                              color: Color(0xFFFF6B6B),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              phone,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: OrixoColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    OrixoBounceTap(
                      child: TactilePillButton(
                        key: const Key('suspended_logout_btn'),
                        height: 48,
                        onPressed: () async {
                          await controller.logout();
                          if (context.mounted) context.go('/auth');
                        },
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OrixoIcon(
                              Icons.logout_rounded,
                              size: 18,
                              color: Color(0xFFFF6B6B),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'خروج از این شماره',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFF6B6B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
