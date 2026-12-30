import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';

/// Full-bleed Volt-Lime Onboarding Carousel (Next -> Next -> Login)
/// Silently pre-caches the selected gender's 3D rig/skin in the background while reading.
class IntroCarouselScreen extends StatefulWidget {
  const IntroCarouselScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<IntroCarouselScreen> createState() => _IntroCarouselScreenState();
}

class _IntroCarouselScreenState extends State<IntroCarouselScreen> {
  int _slideIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.startSilentGenderPrecache();
  }

  Future<void> _finishIntro() async {
    await widget.controller.markIntroSeen();
    if (mounted) {
      context.go('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final slides = [
      (title: l10n.slide1Title, subtitle: l10n.slide1Subtitle, icon: Icons.view_in_ar_rounded, tag: '360° 3D ENGINE'),
      (title: l10n.slide2Title, subtitle: l10n.slide2Subtitle, icon: Icons.camera_enhance_rounded, tag: 'ROM 92° · CAMERA AI'),
      (title: l10n.slide3Title, subtitle: l10n.slide3Subtitle, icon: Icons.military_tech_rounded, tag: 'RANK E → S'),
    ];

    final current = slides[_slideIndex];

    return Scaffold(
      body: OnboardingVoltBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                child: ListenableBuilder(
                  listenable: widget.controller,
                  builder: (context, _) {
                    final genderLabel = widget.controller.selectedGender == 'male'
                        ? l10n.maleLabel
                        : l10n.femaleLabel;
                    final pct = widget.controller.silentCachePercent;
                    final cacheLabel = pct >= 100
                        ? l10n.silentCacheReady(
                            widget.controller.selectedGender == 'male' ? '12.1' : '12.4',
                          )
                        : l10n.silentCacheProgress(pct);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Row: Silent 3D Cache Status + Gender Selector Chip
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: TactilePillButton(
                                height: 36,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                onPressed: null,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: OrixoColors.voltLime,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        cacheLabel,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: OrixoColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TactilePillButton(
                              height: 36,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              selected: true,
                              onPressed: () {
                                final next = widget.controller.selectedGender == 'male'
                                    ? 'female'
                                    : 'male';
                                widget.controller.setGender(next);
                              },
                              child: Text(
                                l10n.genderRigChip(genderLabel),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: OrixoColors.voltLime,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Stylized Hero Visual Ring (Matching Reference Centerpiece)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          child: Container(
                            key: ValueKey(_slideIndex),
                            height: 230,
                            alignment: Alignment.center,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 205,
                                  height: 205,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [Color(0xFF141B0D), Color(0xFF060905)],
                                    ),
                                    border: Border.all(
                                      color: OrixoColors.voltLime.withValues(alpha: 0.55),
                                      width: 2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x4CC2FF0A),
                                        blurRadius: 42,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    OrixoIcon(
                                      current.icon,
                                      size: 74,
                                      color: OrixoColors.voltLime,
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0x26C2FF0A),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: OrixoColors.borderLimeSoft,
                                        ),
                                      ),
                                      child: Text(
                                        current.tag,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.1,
                                          color: OrixoColors.voltLime,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const Spacer(),

                        // Slide Dots
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(slides.length, (i) {
                            final active = i == _slideIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 7,
                              width: active ? 28 : 8,
                              decoration: BoxDecoration(
                                color: active
                                    ? OrixoColors.voltLime
                                    : const Color(0x44FFFFFF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 22),

                        // Slide Headline & Copy
                        Text(
                          current.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                            color: OrixoColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          current.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.55,
                            color: OrixoColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Exact Reference Bottom Dual Action Pills (Dark Back + Volt Next)
                        // Directional flow arrows follow RTL/LTR reading direction with chunky bold stroke
                        Row(
                          children: [
                            Expanded(
                              child: TactilePillButton(
                                height: 56,
                                onPressed: () {
                                  if (_slideIndex > 0) {
                                    setState(() => _slideIndex--);
                                  } else {
                                    context.go('/language');
                                  }
                                },
                                child: const OrixoArrowIcon(
                                  isForward: false,
                                  color: OrixoColors.voltLime,
                                  size: 22,
                                  strokeWidth: 2.9,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: TactileVoltButton(
                                height: 56,
                                borderRadius: 999,
                                onPressed: () {
                                  if (_slideIndex < slides.length - 1) {
                                    setState(() => _slideIndex++);
                                  } else {
                                    _finishIntro();
                                  }
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _slideIndex == slides.length - 1
                                          ? l10n.getStartedBtn
                                          : l10n.nextBtn,
                                    ),
                                    const SizedBox(width: 10),
                                    const OrixoArrowIcon(
                                      isForward: true,
                                      color: OrixoColors.textOnVolt,
                                      size: 20,
                                      strokeWidth: 3.0,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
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
