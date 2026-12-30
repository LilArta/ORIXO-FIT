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

  testWidgets('First launch shows bilingual Language Picker with LTR-locked OrixoIcon',
      (tester) async {
    final controller = OrixoAppController();
    await controller.init();

    await tester.pumpWidget(OrixoFitApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('ORIXO-FIT'), findsOneWidget);
    expect(find.text('فارسی (ایران)'), findsOneWidget);
    expect(find.text('English (Global)'), findsOneWidget);

    // Verify OrixoIcon strictly enforces TextDirection.ltr even in Persian RTL mode
    final iconDirectionality = tester.widget<Directionality>(
      find.descendant(
        of: find.byType(OrixoIcon).first,
        matching: find.byType(Directionality),
      ),
    );
    expect(iconDirectionality.textDirection, TextDirection.ltr);

    // Switch to English and confirm live update
    await tester.tap(find.text('English (Global)'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Your Language'), findsOneWidget);
  });
}
