import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/utils/orixo_numerals.dart';

/// Full-bleed Volt-Lime Onboarding Carousel (Next -> Next -> Login)
/// Features real 3D athletic hero artwork, smooth iOS PageView swiping,
/// tactile Next/Back buttons, and silent gender-filtered 3D pre-caching.
class IntroCarouselScreen extends StatefulWidget {
  const IntroCarouselScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<IntroCarouselScreen> createState() => _IntroCarouselScreenState();
}

class _IntroCarouselScreenState extends State<IntroCarouselScreen> {
  final PageController _pageController = PageController();
  int _slideIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.startSilentGenderPrecache();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goNext(int totalSlides) async {
    if (_slideIndex < totalSlides - 1) {
      final target = _slideIndex + 1;
      setState(() => _slideIndex = target);
      if (_pageController.hasClients) {
        await _pageController.animateToPage(
          target,
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
        );
      }
    } else {
      await widget.controller.markIntroSeen();
      if (mounted) {
        context.go('/auth');
      }
    }
  }

  Future<void> _goBack() async {
    if (_slideIndex > 0) {
      final target = _slideIndex - 1;
      setState(() => _slideIndex = target);
      if (_pageController.hasClients) {
        await _pageController.animateToPage(
          target,
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
        );
      }
    } else {
      context.go('/language');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isFa = widget.controller.isPersian;

    final slides = [
      (
        title: OrixoNumerals.smartFormat(l10n.slide1Title, isPersianLocale: isFa),
        subtitle: OrixoNumerals.smartFormat(l10n.slide1Subtitle, isPersianLocale: isFa),
        asset: 'assets/images/intro_slide_1.jpg',
        tag: '360° 3D ENGINE',
      ),
      (
        title: OrixoNumerals.smartFormat(l10n.slide2Title, isPersianLocale: isFa),
        subtitle: OrixoNumerals.smartFormat(l10n.slide2Subtitle, isPersianLocale: isFa),
        asset: 'assets/images/intro_slide_2.jpg',
        tag: 'ROM 92° · CAMERA AI',
      ),
      (
        title: OrixoNumerals.smartFormat(l10n.slide3Title, isPersianLocale: isFa),
        subtitle: OrixoNumerals.smartFormat(l10n.slide3Subtitle, isPersianLocale: isFa),
        asset: 'assets/images/intro_slide_3.jpg',
        tag: 'HUNTER RANK E → S',
      ),
    ];

    final current = slides[_slideIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF060805),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Full-Bleed Swipeable 3D Athletic Hero Artwork
              PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) {
                  if (_slideIndex != index) {
                    setState(() => _slideIndex = index);
                  }
                },
                itemBuilder: (context, index) {
                  return Image.asset(
                    slides[index].asset,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  );
                },
              ),

              // 2. Smooth Bottom Gradient Mask ensuring crisp text contrast
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.44, 0.66, 0.82, 1.0],
                      colors: [
                        Color(0x40060805),
                        Color(0x00060805),
                        Color(0xCC060805),
                        Color(0xF7060805),
                        Color(0xFF060805),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Foreground Controls (Top Cache/Gender Bar + Bottom Copy & Dual Buttons)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Bar: Only this tiny subtree rebuilds when cache % ticks
                      ListenableBuilder(
                        listenable: widget.controller,
                        builder: (context, _) {
                          final genderLabel = widget.controller.selectedGender == 'male'
                              ? l10n.maleLabel
                              : l10n.femaleLabel;
                          final pct = widget.controller.silentCachePercent;
                          final cacheLabel = OrixoNumerals.smartFormat(
                            pct >= 100
                                ? l10n.silentCacheReady(
                                    widget.controller.selectedGender == 'male'
                                        ? '12.1'
                                        : '12.4',
                                  )
                                : l10n.silentCacheProgress(pct),
                            isPersianLocale: isFa,
                          );

                          return Row(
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
                                  OrixoNumerals.smartFormat(
                                    l10n.genderRigChip(genderLabel),
                                    isPersianLocale: isFa,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: OrixoColors.voltLime,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const Spacer(),

                      // Crisp Technical Tag Pill (Always Latin digits via ModamPro Standard)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x33C2FF0A),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: OrixoColors.borderLimeSoft),
                          ),
                          child: Text(
                            current.tag,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: OrixoColors.voltLime,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Slide Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(slides.length, (i) {
                          final active = i == _slideIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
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
                      const SizedBox(height: 18),

                      // Animated Slide Headline & Copy
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        child: Column(
                          key: ValueKey(_slideIndex),
                          children: [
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Dual Tactile Action Pills (Back + Next/Get Started)
                      Row(
                        children: [
                          Expanded(
                            child: TactilePillButton(
                              key: const Key('intro_back_btn'),
                              height: 56,
                              onPressed: _goBack,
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
                              key: const Key('intro_next_btn'),
                              height: 56,
                              borderRadius: 999,
                              onPressed: () => _goNext(slides.length),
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
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
