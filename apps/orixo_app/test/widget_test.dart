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
      'Full end-to-end flow: Figma Launch -> 3 Intro Slides -> Phone Auth -> 5-digit OTP -> Profile Setup -> Floating Navbar Dashboard',
      (tester) async {
    final controller = OrixoAppController();
    addTearDown(controller.dispose);
    await controller.init();

    await tester.pumpWidget(OrixoFitApp(controller: controller));
    // Screen 00: Launch screen shows overline & brand symbol before advancing to Intro
    expect(find.text('ORIXOFIT  /  PERFORMANCE'), findsOneWidget);
    expect(find.byKey(const Key('launch_brand_symbol')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Screens 01 -> 02 -> 03 -> dot navigation -> Start
    expect(find.text('برنامهٔ تو،\nبا ریتم خودت'), findsOneWidget);
    expect(find.text('برنامهٔ شخصی'), findsOneWidget);
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    expect(find.text('بشقابت را بشناس،\nآگاهانه انتخاب کن'), findsOneWidget);
    expect(find.text('اسکن غذا با AI'), findsOneWidget);

    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    expect(find.text('هر روز یک قدم،\nبا فرم درست‌تر'), findsOneWidget);
    expect(find.text('بررسی فرم با AI'), findsOneWidget);

    // Pagination dot jump back to slide 2 -> forward -> Start
    await tester.tap(find.byKey(const Key('intro_dot_1')));
    await tester.pumpAndSettle();
    expect(find.text('بشقابت را بشناس،\nآگاهانه انتخاب کن'), findsOneWidget);

    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();

    // Screen 05: Phone Login (`18:31`)
    expect(find.text('مسیرت از اینجا شروع می‌شه'), findsOneWidget);
    expect(find.text('شماره موبایل'), findsOneWidget);
    expect(find.text('IR'), findsOneWidget);
    expect(find.text('دریافت کد ورود'), findsOneWidget);

    final phoneField =
        tester.widget<TextField>(find.byKey(const Key('phone_input_field')));
    expect(phoneField.controller?.text, isEmpty);

    // Enter mobile number and submit Done -> dismisses keyboard cleanly
    await tester.enterText(
        find.byKey(const Key('phone_input_field')), '09121112233');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    // Request OTP -> switches cleanly to Screen 06 (`18:61`)
    await tester.tap(find.byKey(const Key('send_otp_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mock_otp_top_banner')), findsOneWidget);
    expect(find.text('کد رو وارد کن'), findsOneWidget);
    expect(find.text('کد پنج‌رقمی پیامک‌شده رو وارد کن.'), findsOneWidget);
    expect(find.text('دریافت مجدد کد'), findsOneWidget);
    expect(find.text('ویرایش شماره'), findsOneWidget);

    final resendBtn =
        tester.widget<TextButton>(find.byKey(const Key('resend_otp_btn')));
    expect(resendBtn.onPressed, isNotNull);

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

    // Enter the 5-digit code -> runs Checking0..8 pentagon orbit -> checkmark -> Profile Setup
    await tester.enterText(
        find.byKey(const Key('otp_input_field')), fiveDigitCode);
    await tester.pump(const Duration(milliseconds: 1250));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Profile Setup screen checks:
    // 1) Light jumping question is visible WITHOUT parenthetical "(مثل برپی)"
    expect(find.text('ساخت پروفایل ورزشی شما'), findsOneWidget);
    expect(find.text('حرکات پرشی سبک را می‌توانید انجام دهید؟'), findsOneWidget);
    expect(find.textContaining('مثل برپی'), findsNothing);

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

    // Close sheet, inspect Pro Profile tab (Identity + Avatar Picker, Body/BMI without log-weight, Offline 3D, Prefs, Events), then logout!
    Navigator.of(tester.element(find.text('اقدام سریع'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();

    final profileList = find.byKey(const ValueKey('profile_tab_listview'));
    expect(find.byKey(const Key('profile_avatar_picker_btn')), findsOneWidget);
    expect(find.text('0 / 500 XP'), findsOneWidget);
    expect(find.text('0 PR'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('ثبت وزن امروز'), findsNothing);
    expect(find.text('اتصال به مربی'), findsNothing);

    await tester.dragUntilVisible(
      find.text('وضعیت بدنی و مفاصل'),
      profileList,
      const Offset(0, -250),
    );
    expect(find.text('وضعیت بدنی و مفاصل'), findsOneWidget);
    expect(find.text('ثبت وزن امروز'), findsNothing);

    await tester.dragUntilVisible(
      find.text('مدیریت حافظه آفلاین 3D'),
      profileList,
      const Offset(0, -250),
    );
    expect(find.text('مدیریت حافظه آفلاین 3D'), findsOneWidget);
    expect(find.text('0.0 / 104 MB'), findsOneWidget);
    expect(find.text('حافظه آفلاین خالی است'), findsOneWidget);

    await tester.dragUntilVisible(
      find.byKey(const Key('profile_download_offline_btn')),
      profileList,
      const Offset(0, -150),
    );
    await tester.ensureVisible(
      find.byKey(const Key('profile_download_offline_btn')),
    );
    await tester.tap(find.byKey(const Key('profile_download_offline_btn')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('0.0 / 104 MB'), findsNothing);

    await tester.tap(find.byKey(const Key('profile_clear_cache_btn')));
    await tester.pumpAndSettle();
    expect(find.text('0.0 / 104 MB'), findsOneWidget);
    expect(find.text('حافظه آفلاین خالی است'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('تنظیمات تمرین و اپلیکیشن'),
      profileList,
      const Offset(0, -250),
    );
    expect(find.text('تنظیمات تمرین و اپلیکیشن'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('رویدادها و چالش‌ها (Events)'),
      profileList,
      const Offset(0, -250),
    );
    expect(find.text('رویدادها و چالش‌ها (Events)'), findsOneWidget);

    await tester.dragUntilVisible(
      find.byKey(const Key('event_toggle_event_pushup_500')),
      profileList,
      const Offset(0, -200),
    );
    await tester.ensureVisible(
      find.byKey(const Key('event_toggle_event_pushup_500')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event_toggle_event_pushup_500')));
    await tester.pumpAndSettle();
    expect(find.text('در حال انجام ✓'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('خروج از حساب'),
      profileList,
      const Offset(0, -250),
    );
    await tester.tap(find.text('خروج از حساب'));
    await tester.pumpAndSettle();
    expect(find.text('مسیرت از اینجا شروع می‌شه'), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('phone_input_field')), '09121112233');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send_otp_btn')));
    await tester.pumpAndSettle();

    final bannerTexts2 = tester
        .widgetList<Text>(find.descendant(
          of: find.byKey(const Key('mock_otp_top_banner')),
          matching: find.byType(Text),
        ))
        .map((t) => t.data ?? '')
        .toList();
    final secondCode =
        bannerTexts2.firstWhere((s) => RegExp(r'^\d{5}$').hasMatch(s));
    await tester.enterText(
        find.byKey(const Key('otp_input_field')), secondCode);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Lands straight on Dashboard with saved name 'آرتا' and native Oryx Apex logo badge
    expect(find.text('ساخت پروفایل ورزشی شما'), findsNothing);
    expect(find.text('سلام آرتا'), findsOneWidget);
    expect(find.byKey(const Key('dashboard_brand_logo')), findsOneWidget);

    // Live Admin Reset Profile Form -> instantly redirects to Profile Setup with previous name pre-filled!
    await controller.adminResetUserOnboarding('09121112233');
    await tester.pumpAndSettle();
    expect(find.text('ساخت پروفایل ورزشی شما'), findsOneWidget);
    final prefilledName = tester
        .widget<TextField>(find.byKey(const Key('profile_name_field')))
        .controller
        ?.text;
    expect(prefilledName, 'آرتا');

    // Save edited profile -> back to Dashboard
    final submitAgainBtn = find.byKey(const Key('profile_submit_btn'));
    await tester.ensureVisible(submitAgainBtn);
    await tester.tap(submitAgainBtn);
    await tester.pumpAndSettle();
    expect(find.text('سلام آرتا'), findsOneWidget);

    // Live Admin Suspend -> instantly blocks entire website on /suspended!
    await controller.adminToggleBanUser('09121112233');
    await tester.pumpAndSettle();
    expect(find.text('دسترسی شما مسدود شده است'), findsOneWidget);

    // Live Admin Unsuspend -> instantly unlocks back to Dashboard!
    await controller.adminToggleBanUser('09121112233');
    await tester.pumpAndSettle();
    expect(find.text('سلام آرتا'), findsOneWidget);

    // Regular user Profile tab must NOT have admin delete-account button
    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete_account_btn')), findsNothing);

    // Open dedicated Owner Admin Panel via secret long-press on OX badge in Home tab
    await tester.tap(find.byKey(const Key('nav_tab_home')));
    await tester.pumpAndSettle();
    await tester.longPress(find.byKey(const Key('owner_admin_secret_trigger')));
    await tester.pumpAndSettle();

    expect(find.text('پنل مدیریت اوریکسوفیت'), findsOneWidget);
    expect(find.byKey(const Key('admin_brand_logo')), findsOneWidget);

    // Switch to Users tab and delete the test user from Owner Admin Panel
    await tester.tap(find.byKey(const Key('admin_tab_users')));
    await tester.pumpAndSettle();
    expect(find.text('مدیریت کاربران و دسترسی‌ها'), findsOneWidget);

    await tester.tap(find.byKey(const Key('admin_user_menu_09121112233')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('admin_delete_user_09121112233')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('admin_confirm_delete_btn')));
    await tester.pumpAndSettle();

    // Exit Admin Panel -> since active user was deleted, lands on Auth screen
    await tester.tap(find.byKey(const Key('admin_exit_btn')));
    await tester.pumpAndSettle();
    expect(find.text('مسیرت از اینجا شروع می‌شه'), findsOneWidget);

    // Re-login with deleted phone -> treated as brand-new user -> opens Profile Setup!
    await tester.enterText(
        find.byKey(const Key('phone_input_field')), '09121112233');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send_otp_btn')));
    await tester.pumpAndSettle();

    final bannerTexts3 = tester
        .widgetList<Text>(find.descendant(
          of: find.byKey(const Key('mock_otp_top_banner')),
          matching: find.byType(Text),
        ))
        .map((t) => t.data ?? '')
        .toList();
    final thirdCode =
        bannerTexts3.firstWhere((s) => RegExp(r'^\d{5}$').hasMatch(s));
    await tester.enterText(
        find.byKey(const Key('otp_input_field')), thirdCode);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    expect(find.text('ساخت پروفایل ورزشی شما'), findsOneWidget);
  });
}
