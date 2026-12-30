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

  testWidgets('App opens directly on Persian 3-slide Intro -> focused Phone Login -> top mock OTP',
      (tester) async {
    final controller = OrixoAppController();
    addTearDown(controller.dispose);
    await controller.init();

    await tester.pumpWidget(OrixoFitApp(controller: controller));
    await tester.pumpAndSettle();

    // Launches directly into Slide 1 (no Language Picker, no top cache/gender pills)
    expect(find.text('تمرین حرفه‌ای، بدون محدودیت'), findsOneWidget);
    expect(find.text('English (Global)'), findsNothing);

    // Slide 1 -> Slide 2
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    expect(find.text('محاسبه دقیق، حتی برای غذاهای ایرانی'), findsOneWidget);

    // Slide 2 -> Slide 3
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    expect(find.text('هر تمرین یک مرحله بالاتر'), findsOneWidget);
    expect(find.text('XP 2,450'), findsOneWidget);

    // Back from Slide 3 -> Slide 2
    await tester.tap(find.byKey(const Key('intro_back_btn')));
    await tester.pumpAndSettle();
    expect(find.text('محاسبه دقیق، حتی برای غذاهای ایرانی'), findsOneWidget);

    // Forward to Slide 3 -> Start -> Phone Login
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intro_next_btn')));
    await tester.pumpAndSettle();

    // Phone login starts empty with no English toggle
    expect(find.text('ورود با شماره موبایل'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    final phoneField = tester.widget<TextField>(find.byKey(const Key('phone_input_field')));
    expect(phoneField.controller?.text, isEmpty);

    // Tapping phone field enters distraction-free focus mode (hides title & button)
    await tester.tap(find.byKey(const Key('phone_input_field')));
    await tester.pumpAndSettle();
    expect(find.text('ورود با شماره موبایل'), findsNothing);
    expect(find.byKey(const Key('send_otp_btn')), findsNothing);
    expect(find.text('شماره موبایل'), findsOneWidget);

    // Enter mobile number and submit keyboard Done -> returns to main login screen
    await tester.enterText(find.byKey(const Key('phone_input_field')), '09121112233');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('ورود با شماره موبایل'), findsOneWidget);
    expect(find.byKey(const Key('send_otp_btn')), findsOneWidget);

    // Tap "دریافت کد تایید" -> shows top floating mock SMS banner & empty OTP input
    await tester.tap(find.byKey(const Key('send_otp_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mock_otp_top_banner')), findsOneWidget);
    final otpField = tester.widget<TextField>(find.byKey(const Key('otp_input_field')));
    expect(otpField.controller?.text, isEmpty);
  });
}
