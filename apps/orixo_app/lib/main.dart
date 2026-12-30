import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'ui/core/router/app_router.dart';
import 'ui/core/state/app_controller.dart';
import 'ui/core/theme/orixo_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  final controller = OrixoAppController();
  await controller.init();

  runApp(OrixoFitApp(controller: controller));
}

class OrixoFitApp extends StatefulWidget {
  const OrixoFitApp({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<OrixoFitApp> createState() => _OrixoFitAppState();
}

class _OrixoFitAppState extends State<OrixoFitApp> {
  late final GoRouter _router;
  late final ThemeData _theme;

  @override
  void initState() {
    super.initState();
    _router = buildAppRouter(widget.controller);
    _theme = buildOrixoTheme();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: widget.controller.localeNotifier,
      builder: (context, locale, _) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'ORIXO-FIT',
          locale: locale,
          supportedLocales: const [
            Locale('fa'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: _theme,
          routerConfig: _router,
          builder: (context, child) => OrixoLocaleTransition(
            localeCode: locale.languageCode,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
