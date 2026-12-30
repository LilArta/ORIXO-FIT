import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orixo_app/main.dart';
import 'package:orixo_app/ui/core/state/app_controller.dart';
import 'package:orixo_app/ui/core/theme/orixo_theme.dart';
import 'package:orixo_app/ui/core/utils/orixo_numerals.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('OrixoNumerals keeps Latin digits in 3D/English tags and uses Persian in Persian context', () {
    expect(OrixoNumerals.smartFormat('3D ✓'), '3D ✓');
    expect(OrixoNumerals.smartFormat('360° 3D ENGINE'), '360° 3D ENGINE');
    expect(OrixoNumerals.smartFormat('684 3D'), '684 3D');
    expect(OrixoNumerals.smartFormat('684 حرکت 3D'), '۶۸۴ حرکت 3D');
    expect(OrixoNumerals.smartFormat('ست 3 از 4 • 80 کیلوگرم'), 'ست ۳ از ۴ • ۸۰ کیلوگرم');
    expect(OrixoNumerals.smartFormat('پک 3D آماده (12.1 MB)'), 'پک 3D آماده (12.1 MB)');
    expect(OrixoNumerals.smartFormat('+120 XP'), '+120 XP');
    expect(OrixoNumerals.smartFormat('684 حرکت', isPersianLocale: false), '684 حرکت');
  });

  test('OrixoArrowIcon follows RTL/LTR reading direction with chunky bold stroke', () {
    const forwardArrow = OrixoArrowIcon(isForward: true);
    const backArrow = OrixoArrowIcon(isForward: false);
    expect(forwardArrow.pointsLeftFor(TextDirection.rtl), isTrue);
    expect(forwardArrow.pointsLeftFor(TextDirection.ltr), isFalse);
    expect(backArrow.pointsLeftFor(TextDirection.rtl), isFalse);
    expect(backArrow.pointsLeftFor(TextDirection.ltr), isTrue);
  });

  testWidgets(
      'Full end-to-end flow: Intro -> Phone Focus -> 5-digit OTP + 2m cooldown -> Profile Setup (no jumping/awakening) -> Floating Navbar Dashboard',
      (tester) async {
    final controller = OrixoAppController();
    addTearDown(controller.dispose);
    await controller.init();

    await tester.pumpWidget(OrixoFitApp(controller: controller));
    await tester.pumpAndSettle();

    // Slide 1 -> Slide 2 -> Slide 3 -> Back -> Forward -> Start
    expect(find.text('تمرین حرفه‌ای، بدون محدودیت'), findsOneWidget);
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    expect(find.text('محاسبه دقیق، حتی برای غذاهای ایرانی'), findsOneWidget);

    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    expect(find.text('هر تمرین یک مرحله بالاتر'), findsOneWidget);
    expect(find.text('XP 2,450'), findsOneWidget);

    await tester.tap(find.byKey(const Key('intro_back_btn')));
    await tester.pumpAndSettle();
    expect(find.text('محاسبه دقیق، حتی برای غذاهای ایرانی'), findsOneWidget);

    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();

    // Auth screen: verify circular back button (46x46) & empty phone input
    expect(find.text('ورود با شماره موبایل'), findsOneWidget);
    final backSize = tester.getSize(find.byKey(const Key('auth_back_btn')));
    expect(backSize.width, 46.0);
    expect(backSize.height, 46.0);

    final phoneField =
        tester.widget<TextField>(find.byKey(const Key('phone_input_field')));
    expect(phoneField.controller?.text, isEmpty);

    // Tapping phone field enters smooth distraction-free focus mode
    await tester.tap(find.byKey(const Key('phone_input_field')));
    await tester.pumpAndSettle();
    expect(find.text('ورود با شماره موبایل'), findsNothing);
    expect(find.byKey(const Key('send_otp_btn')), findsNothing);
    expect(find.text('شماره موبایل'), findsOneWidget);

    // Enter mobile number and submit Done -> returns smoothly to full login view
    await tester.enterText(
        find.byKey(const Key('phone_input_field')), '09121112233');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('ورود با شماره موبایل'), findsOneWidget);
    expect(find.byKey(const Key('send_otp_btn')), findsOneWidget);

    // Request OTP -> shows top floating 5-digit mock SMS banner & enforces 2-min resend cooldown
    await tester.tap(find.byKey(const Key('send_otp_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mock_otp_top_banner')), findsOneWidget);

    final resendBtn =
        tester.widget<TextButton>(find.byKey(const Key('resend_otp_btn')));
    expect(resendBtn.onPressed, isNull); // Disabled during 2-minute anti-spam cooldown

    // Extract the 5-digit preview code from the top SMS banner
    final bannerTexts = tester
        .widgetList<Text>(find.descendant(
          of: find.byKey(const Key('mock_otp_top_banner')),
          matching: find.byType(Text),
        ))
        .map((t) => t.data ?? '')
        .toList();
    final fiveDigitCode = bannerTexts.firstWhere(
      (s) => RegExp(r'^\d{5}$').hasMatch(s),
    );
    expect(fiveDigitCode.length, 5);

    // Enter the 5-digit code -> auto-triggers orbit/converge/checkmark animation -> navigates to Profile Setup
    await tester.enterText(
        find.byKey(const Key('otp_input_field')), fiveDigitCode);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Profile Setup screen checks:
    // 1) Light jumping question is completely removed
    expect(find.text('ساخت پروفایل ورزشی شما'), findsOneWidget);
    expect(find.textContaining('حرکات پرشی سبک'), findsNothing);

    // 2) Tapping display name enters distraction-free focus mode & Done exits it
    await tester.tap(find.byKey(const Key('profile_name_field')));
    await tester.pumpAndSettle();
    expect(find.text('ساخت پروفایل ورزشی شما'), findsNothing);

    await tester.enterText(find.byKey(const Key('profile_name_field')), 'آرتا');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('ساخت پروفایل ورزشی شما'), findsOneWidget);

    // 3) Submitting goes DIRECTLY to Dashboard (System Awakening screen removed)
    final submitBtn = find.byKey(const Key('profile_submit_btn'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('بیداری سیستم'), findsNothing);
    expect(find.byKey(const Key('navbar_center_fab')), findsOneWidget);

    // Dashboard Floating Curved Navbar tabs & center FAB
    await tester.tap(find.byKey(const Key('nav_tab_gym')));
    await tester.pumpAndSettle();
    expect(find.text('باشگاه'), findsOneWidget);

    await tester.tap(find.byKey(const Key('navbar_center_fab')));
    await tester.pumpAndSettle();
    expect(find.text('اقدام سریع'), findsOneWidget);
  });
}
