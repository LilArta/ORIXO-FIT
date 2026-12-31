import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/figma_onboarding_tokens.dart';

/// Screens 01, 02, 03 (`1:58`, `1:97`, `1:136`) — Figma Onboarding Slides
/// - Pure carbon `#000000` canvas with supplied full-bleed photography & exact 7-stop fade
/// - Top-left `orixofit` brand mark + label (`28×28` + `12px` SemiBold)
/// - Bottom RTL stack: `#0C0C0C` badge pill with `#2455FF` dot, `28px` Modam Bold headline,
///   `16px` Modam Regular description, RTL 3-dot pagination (`48×48` touch targets),
///   and full-width `56px` `#2563EB` CTA button (`ادامه` / `شروع کنیم`).
class IntroCarouselScreen extends StatefulWidget {
  const IntroCarouselScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<IntroCarouselScreen> createState() => _IntroCarouselScreenState();
}

class _IntroCarouselScreenState extends State<IntroCarouselScreen> {
  final PageController _pageController = PageController();
  int _slideIndex = 0;

  static const _slides = [
    (
      badge: 'برنامهٔ شخصی',
      title: 'برنامهٔ تو،\nبا ریتم خودت',
      description:
          'خودت برنامه بچین یا با مربی پیش برو.\nتمرین و تغذیه‌ات را یک‌جا همراه داشته باش.',
      cta: 'ادامه',
      asset: FigmaOrixoAssets.slide1Hero,
      fullHeightHero: false, // 650/844 in Figma 1:58
    ),
    (
      badge: 'اسکن غذا با AI',
      title: 'بشقابت را بشناس،\nآگاهانه انتخاب کن',
      description:
          'از غذایت عکس بگیر؛ هوش مصنوعی کالری،\nپروتئین و کربوهیدراتش را تخمین می‌زند.',
      cta: 'ادامه',
      asset: FigmaOrixoAssets.slide2Hero,
      fullHeightHero: true, // 844/844 in Figma 1:97
    ),
    (
      badge: 'بررسی فرم با AI',
      title: 'هر روز یک قدم،\nبا فرم درست‌تر',
      description:
          'پیشنهاد تمرین امروزت را بگیر و با دوربین،\nفرم و دامنهٔ حرکتت را بررسی کن.',
      cta: 'شروع کنیم',
      asset: FigmaOrixoAssets.slide3Hero,
      fullHeightHero: false, // 650/844 in Figma 1:136
    ),
  ];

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

  Future<void> _goToSlide(int target) async {
    if (target == _slideIndex || target < 0 || target >= _slides.length) return;
    setState(() => _slideIndex = target);
    if (_pageController.hasClients) {
      await _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _handleNext() async {
    if (_slideIndex < _slides.length - 1) {
      await _goToSlide(_slideIndex + 1);
    } else {
      await widget.controller.markIntroSeen();
      if (mounted) {
        context.go('/auth');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final safe = OrixoSafeMetrics.of(context);
    final current = _slides[_slideIndex];
    final topHeaderOffset = (safe.top + 14.5).clamp(24.0, 82.0);
    final bottomCtaPad = (safe.bottom + 24.0).clamp(24.0, 56.0);

    return Scaffold(
      backgroundColor: FigmaOrixoColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final h = constraints.maxHeight;
              return Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Swipeable Full-Bleed Hero Photos matching exact Figma crop heights
                  PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _slides.length,
                    onPageChanged: (idx) {
                      if (idx != _slideIndex) {
                        setState(() => _slideIndex = idx);
                      }
                    },
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      final heroHeight =
                          slide.fullHeightHero ? h : h * (650.0 / 844.0);
                      return Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: double.infinity,
                          height: heroHeight,
                          child: Image.asset(
                            slide.asset,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          ),
                        ),
                      );
                    },
                  ),

                  // 2. Exact 7-Stop Hero Fade to Carbon (`#000000`)
                  const FigmaHeroFadeOverlay(isAuth: false),

                  // 3. Top-Left `orixofit` Brand Symbol + Label (`24, 70.5`)
                  FigmaTopBrandHeader(topOffset: topHeaderOffset),

                  // 4. Bottom Content Stack (Badge -> Headline -> Description -> Dots -> CTA)
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: bottomCtaPad,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Dissolve-animated Badge + Headline + Description (`250ms easeOut`)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeOut,
                          transitionBuilder: (child, anim) =>
                              FadeTransition(opacity: anim, child: child),
                          child: Column(
                            key: ValueKey('intro_copy_$_slideIndex'),
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Image label badge pill (aligned right/start in RTL)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FigmaOrixoColors.badgeSurface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: FigmaOrixoColors.badgeDot,
                                          borderRadius:
                                              BorderRadius.circular(3.5),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        current.badge,
                                        style: FigmaOrixoType.modam(
                                          size: 12,
                                          weight: FontWeight.w700,
                                          color: FigmaOrixoColors.pureWhite,
                                          height: 18 / 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Headline (`28px` Modam Bold, `lh=40`)
                              Text(
                                current.title,
                                textAlign: TextAlign.right,
                                style: FigmaOrixoType.modam(
                                  size: 28,
                                  weight: FontWeight.w700,
                                  color: FigmaOrixoColors.pureWhite,
                                  height: 40 / 28,
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Description (`16px` Modam Regular, `lh=24`, `#B6BECC`)
                              Text(
                                current.description,
                                textAlign: TextAlign.right,
                                style: FigmaOrixoType.modam(
                                  size: 16,
                                  weight: FontWeight.w400,
                                  color: FigmaOrixoColors.textSecondary,
                                  height: 24 / 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Pagination Dots (`128px` span, `48×48` touch targets, RTL order: Slide 0 on right)
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(_slides.length, (index) {
                              final active = index == _slideIndex;
                              return GestureDetector(
                                key: Key('intro_dot_$index'),
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _goToSlide(index),
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 250),
                                      curve: Curves.easeOut,
                                      width: active ? 16 : 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? FigmaOrixoColors.primary
                                            : FigmaOrixoColors.inputBorder,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Primary CTA Button (`342×56`, `r=16`, `#2563EB`)
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            key: const Key('intro_next_btn'),
                            onPressed: _handleNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: FigmaOrixoColors.primary,
                              foregroundColor: FigmaOrixoColors.pureWhite,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 22),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                current.cta,
                                key: ValueKey(current.cta),
                                style: FigmaOrixoType.modam(
                                  size: 16,
                                  weight: FontWeight.w700,
                                  color: FigmaOrixoColors.pureWhite,
                                  height: 24 / 16,
                                ),
                              ),
                            ),
                          ),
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
    );
  }
}
