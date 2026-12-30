import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';

class LanguagePickerScreen extends StatelessWidget {
  const LanguagePickerScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: CalorieRaysBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final isFa = controller.isPersian;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Brand Emblem
                        Center(
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [OrixoColors.voltLimeLight, OrixoColors.voltLimeDeep],
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x44C2FF0A),
                                  blurRadius: 28,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                'OX',
                                style: TextStyle(
                                  color: OrixoColors.textOnVolt,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'ORIXO-FIT',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.8,
                            color: OrixoColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.selectLanguageTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: OrixoColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.selectLanguageSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: OrixoColors.textMuted,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Persian Card
                        TactileCarbonCard(
                          highlightBorder: isFa,
                          onTap: () => controller.setLanguage('fa', markChosen: false),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: isFa
                                      ? OrixoColors.voltLime
                                      : const Color(0x14FFFFFF),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text(
                                    'FA',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: isFa
                                          ? OrixoColors.textOnVolt
                                          : OrixoColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'فارسی (ایران)',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: OrixoColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'ورود با شماره موبایل • تقویم شمسی',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: OrixoColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OrixoIcon(
                                isFa ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: isFa ? OrixoColors.voltLime : OrixoColors.textMuted,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // English Card
                        TactileCarbonCard(
                          highlightBorder: !isFa,
                          onTap: () => controller.setLanguage('en', markChosen: false),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: !isFa
                                      ? OrixoColors.voltLime
                                      : const Color(0x14FFFFFF),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text(
                                    'EN',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: !isFa
                                          ? OrixoColors.textOnVolt
                                          : OrixoColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'English (Global)',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: OrixoColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Username, Email & Password',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: OrixoColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OrixoIcon(
                                !isFa ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: !isFa ? OrixoColors.voltLime : OrixoColors.textMuted,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        TactileVoltButton(
                          onPressed: () async {
                            await controller.setLanguage(
                              controller.locale.languageCode,
                              markChosen: true,
                            );
                            controller.startSilentGenderPrecache();
                            if (context.mounted) {
                              context.go('/intro');
                            }
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.continueBtn),
                              const SizedBox(width: 10),
                              const OrixoArrowIcon(
                                isForward: true,
                                size: 20,
                                strokeWidth: 3.0,
                                color: OrixoColors.textOnVolt,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
