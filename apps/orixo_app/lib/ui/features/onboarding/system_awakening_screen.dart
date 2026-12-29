import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';

/// "System Awakening" screen completing gender-filtered offline asset caching (~12 MB)
class SystemAwakeningScreen extends StatefulWidget {
  const SystemAwakeningScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<SystemAwakeningScreen> createState() => _SystemAwakeningScreenState();
}

class _SystemAwakeningScreenState extends State<SystemAwakeningScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.startSilentGenderPrecache();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: CalorieRaysBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ListenableBuilder(
                  listenable: widget.controller,
                  builder: (context, _) {
                    final pct = widget.controller.silentCachePercent;
                    final ready = pct >= 100;
                    final genderLabel = widget.controller.selectedGender == 'male'
                        ? l10n.maleLabel
                        : l10n.femaleLabel;

                    return TactileCarbonCard(
                      padding: const EdgeInsets.all(26),
                      highlightBorder: ready,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0x1EC2FF0A),
                                border: Border.all(
                                  color: OrixoColors.voltLime,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: OrixoIcon(
                                  ready
                                      ? Icons.verified_rounded
                                      : Icons.downloading_rounded,
                                  size: 40,
                                  color: OrixoColors.voltLime,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            l10n.awakeningTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: OrixoColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.awakeningSubtitle(genderLabel),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: OrixoColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: pct / 100.0,
                              minHeight: 12,
                              backgroundColor: const Color(0x1FFFFFFF),
                              valueColor: const AlwaysStoppedAnimation(
                                OrixoColors.voltLime,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '$pct%',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: OrixoColors.voltLime,
                            ),
                          ),
                          const SizedBox(height: 22),

                          TactileVoltButton(
                            onPressed: ready ? () => context.go('/dashboard') : null,
                            child: Text(l10n.enterDashboardBtn),
                          ),
                        ],
                      ),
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
