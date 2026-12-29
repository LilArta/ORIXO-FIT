import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orixo_app/main.dart';
import 'package:orixo_app/ui/core/state/app_controller.dart';
import 'package:orixo_app/ui/core/theme/orixo_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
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
