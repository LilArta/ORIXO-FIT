import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/widgets/orixo_motion.dart';

/// Clean 3-slide Persian Onboarding Carousel with choreographed per-element motion:
/// - Hero visuals: continuous PageController parallax + depth scale + Ken Burns float
/// - Slide 3 Rank S: animated concentric arc sweep, XP count-up & staggered bento cards
/// - Badge tag, Title, Subtitle, Buttons & Indicator Dots each animate on independent
///   staggered timelines so transitions feel tactile, fluid, and intentional.
/// - Anchored low above iOS PWA home indicator (zero phantom Safari bar gap).
class IntroCarouselScreen extends StatefulWidget {
  const IntroCarouselScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<IntroCarouselScreen> createState() => _IntroCarouselScreenState();
}

class _IntroCarouselScreenState extends State<IntroCarouselScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _staggerCtrl;
  late final AnimationController _ambientCtrl;

  int _slideIndex = 0;
  int _slideDirection = 1; // +1 forward (RTL -> left), -1 backward (RTL -> right)

  static const _slides = [
    (
      badge: 'تمرین هوشمند',
      title: 'تمرین حرفه‌ای، بدون محدودیت',
      subtitle:
          'برنامه تمرینی خودت رو بساز، آفلاین وسط باشگاه وزنه‌ها و تایمر استراحتت رو ثبت کن و کنار مربی آنلاین پیشرفت کن.',
      asset: 'assets/images/intro_slide_1.jpg',
    ),
    (
      badge: 'تغذیه هوشمند ایرانی',
      title: 'محاسبه دقیق، حتی برای غذاهای ایرانی',
      subtitle:
          'بدون نیاز به ترازو! فقط بنویس «۱۲ قاشق برنج و ۲ قاشق قورمه‌سبزی» تا کالری و پروتئینت لحظه‌ای محاسبه بشه.',
      asset: 'assets/images/intro_slide_2.jpg',
    ),
    (
      badge: 'ارتقای سطح و مأموریت‌ها',
      title: 'هر تمرین یک مرحله بالاتر',
      subtitle:
          'مأموریت‌های روزانه رو کامل کن، رکورد بشکن، XP بگیر و رتبه‌ت رو از E تا SSS ارتقا بده.',
      asset: null,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    )..forward();

    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();

    // Silent background pre-cache without showing any loading wall
    widget.controller.startSilentGenderPrecache();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _staggerCtrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  void _triggerSlideTransition(int newIndex) {
    if (newIndex == _slideIndex) return;
    setState(() {
      _slideDirection = newIndex > _slideIndex ? 1 : -1;
      _slideIndex = newIndex;
    });
    _staggerCtrl.forward(from: 0.0);
    _ambientCtrl.forward(from: 0.0);
  }

  Future<void> _goNext() async {
    if (_slideIndex < _slides.length - 1) {
      final target = _slideIndex + 1;
      _triggerSlideTransition(target);
      if (_pageController.hasClients) {
        await _pageController.animateToPage(
          target,
          duration: const Duration(milliseconds: 480),
          curve: Curves.easeOutQuart,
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
      _triggerSlideTransition(target);
      if (_pageController.hasClients) {
        await _pageController.animateToPage(
          target,
          duration: const Duration(milliseconds: 480),
          curve: Curves.easeOutQuart,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _slides[_slideIndex];
    final isFirst = _slideIndex == 0;
    final isLast = _slideIndex == _slides.length - 1;
    final safe = OrixoSafeMetrics.of(context);

    // RTL reading flow: forward moves visually toward left (-X), backward toward right (+X)
    final slideSign = _slideDirection > 0 ? -1.0 : 1.0;

    final badgeAnim = CurvedAnimation(
      parent: _staggerCtrl,
      curve: const Interval(0.0, 0.56, curve: Curves.easeOutBack),
    );
    final titleAnim = CurvedAnimation(
      parent: _staggerCtrl,
      curve: const Interval(0.12, 0.72, curve: Curves.easeOutCubic),
    );
    final subtitleAnim = CurvedAnimation(
      parent: _staggerCtrl,
      curve: const Interval(0.24, 0.88, curve: Curves.easeOutCubic),
    );
    final ctaAnim = CurvedAnimation(
      parent: _staggerCtrl,
      curve: const Interval(0.28, 1.0, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: OrixoColors.bgObsidian,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Swipeable Full-Bleed Hero Visuals with Parallax & Depth Scale
              PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: _slides.length,
                onPageChanged: _triggerSlideTransition,
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: Listenable.merge([_pageController, _ambientCtrl]),
                    builder: (context, child) {
                      double page = _slideIndex.toDouble();
                      if (_pageController.hasClients &&
                          _pageController.position.haveDimensions) {
                        page = _pageController.page ?? _slideIndex.toDouble();
                      }
                      final delta = (index - page).clamp(-1.0, 1.0);
                      final absDelta = delta.abs();
                      final depthScale = 1.0 + (absDelta * 0.08);
                      final settleCurve = Curves.easeOutCubic.transform(_ambientCtrl.value);
                      final ambientBreath =
                          1.0 + ((1.0 - settleCurve) * 0.045 * (1.0 - absDelta));
                      final opacity = (1.0 - absDelta * 0.45).clamp(0.4, 1.0);

                      return Opacity(
                        opacity: opacity,
                        child: Transform.translate(
                          offset: Offset(delta * 38, 0),
                          child: Transform.scale(
                            scale: depthScale * ambientBreath,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: _slides[index].asset != null
                        ? Image.asset(
                            _slides[index].asset!,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          )
                        : _RankShowcaseVisual(
                            active: _slideIndex == 2,
                            topSafeInset: safe.top,
                          ),
                  );
                },
              ),

              // 2. Seamless Dark Bottom Gradient Mask for Crisp Typography
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.48, 0.66, 0.80, 1.0],
                      colors: [
                        Color(0x28060805),
                        Color(0x00060805),
                        Color(0xCC060805),
                        Color(0xF8060805),
                        Color(0xFF060805),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Lower-Anchored Story Content, Choreographed Badge/Copy/Buttons & Dots
              Padding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  safe.top,
                  22,
                  safe.bottom + 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),

                    // (A) Independent Tag / Badge Spring Pop Animation
                    Center(
                      child: AnimatedBuilder(
                        animation: badgeAnim,
                        builder: (context, child) {
                          final v = badgeAnim.value;
                          final clampedOpacity = v.clamp(0.0, 1.0);
                          return Opacity(
                            opacity: clampedOpacity,
                            child: Transform.translate(
                              offset: Offset((1.0 - clampedOpacity) * 18 * slideSign, (1.0 - clampedOpacity) * 8),
                              child: Transform.scale(
                                scale: 0.84 + (0.16 * v),
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          key: ValueKey('badge_$_slideIndex'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF171E0E),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0x70C2FF0A),
                              width: 1,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x26C2FF0A),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const OrixoIcon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: OrixoColors.voltLime,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                current.badge,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: OrixoColors.voltLime,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // (B) Independent Title Glide Animation
                    AnimatedBuilder(
                      animation: titleAnim,
                      builder: (context, child) {
                        final v = titleAnim.value.clamp(0.0, 1.0);
                        return Opacity(
                          opacity: v,
                          child: Transform.translate(
                            offset: Offset((1.0 - v) * 26 * slideSign, (1.0 - v) * 12),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        current.title,
                        key: ValueKey('title_$_slideIndex'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          height: 1.3,
                          color: OrixoColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // (C) Staggered Subtitle Soft Rise Animation
                    AnimatedBuilder(
                      animation: subtitleAnim,
                      builder: (context, child) {
                        final v = subtitleAnim.value.clamp(0.0, 1.0);
                        return Opacity(
                          opacity: v,
                          child: Transform.translate(
                            offset: Offset((1.0 - v) * 16 * slideSign, (1.0 - v) * 14),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        current.subtitle,
                        key: ValueKey('subtitle_$_slideIndex'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.58,
                          color: OrixoColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // (D) Independent Action Pills with Morphing Label & Spring Press
                    AnimatedBuilder(
                      animation: ctaAnim,
                      builder: (context, child) {
                        final v = ctaAnim.value.clamp(0.0, 1.0);
                        return Transform.translate(
                          offset: Offset(0, (1.0 - v) * 6),
                          child: child,
                        );
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 260),
                              opacity: isFirst ? 0.45 : 1.0,
                              child: OrixoBounceTap(
                                enabled: !isFirst,
                                child: TactilePillButton(
                                  key: const Key('intro_back_btn'),
                                  height: 54,
                                  onPressed: isFirst ? null : _goBack,
                                  child: AnimatedSize(
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutCubic,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        OrixoArrowIcon(
                                          isForward: false,
                                          color: isFirst
                                              ? OrixoColors.textMuted
                                              : OrixoColors.voltLime,
                                          size: 20,
                                          strokeWidth: 2.8,
                                        ),
                                        if (!isFirst) ...[
                                          const SizedBox(width: 8),
                                          const Text(
                                            'قبلی',
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              color: OrixoColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: OrixoBounceTap(
                              child: TactileVoltButton(
                                key: const Key('intro_next_btn'),
                                height: 54,
                                borderRadius: 999,
                                onPressed: _goNext,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 260),
                                  switchInCurve: Curves.easeOutBack,
                                  switchOutCurve: Curves.easeIn,
                                  transitionBuilder: (child, anim) =>
                                      FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: Offset(0.18 * slideSign, 0),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  ),
                                  child: Row(
                                    key: ValueKey('cta_label_$isLast'),
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(isLast ? 'شروع کنیم' : 'بعدی'),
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
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // (E) Liquid Pill Indicator Dots Below Buttons (Compact & Low)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _slideIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 6.5,
                          width: active ? 30 : 7,
                          decoration: BoxDecoration(
                            color: active
                                ? OrixoColors.voltLime
                                : const Color(0x3DFFFFFF),
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: active
                                ? const [
                                    BoxShadow(
                                      color: Color(0x66C2FF0A),
                                      blurRadius: 10,
                                    ),
                                  ]
                                : null,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 3 Live Hero Visual: Animated Concentric Volt-Lime & Cobalt Rank S Gauge + 3 Staggered Bento Cards.
class _RankShowcaseVisual extends StatefulWidget {
  const _RankShowcaseVisual({
    required this.active,
    required this.topSafeInset,
  });

  final bool active;
  final double topSafeInset;

  @override
  State<_RankShowcaseVisual> createState() => _RankShowcaseVisualState();
}

class _RankShowcaseVisualState extends State<_RankShowcaseVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.active) {
      _ctrl.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _RankShowcaseVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _ctrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gaugeAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.78, curve: Curves.easeOutCubic),
    );
    final card1Anim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.20, 0.72, curve: Curves.easeOutBack),
    );
    final card2Anim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.32, 0.86, curve: Curves.easeOutBack),
    );
    final card3Anim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.44, 1.0, curve: Curves.easeOutBack),
    );

    return CalorieRaysBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bottomReserve = (constraints.maxHeight * 0.34).clamp(165.0, 235.0);
          final availH =
              (constraints.maxHeight - bottomReserve - widget.topSafeInset - 16)
                  .clamp(180.0, 500.0);
          final gaugeSize = (availH * 0.52).clamp(124.0, 196.0);
          final gap = (availH * 0.06).clamp(12.0, 26.0);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              widget.topSafeInset + 10,
              22,
              bottomReserve,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: SizedBox(
                width: (constraints.maxWidth - 44).clamp(280.0, 440.0),
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    final xpVal = (2450 * gaugeAnim.value).round();
                    final xpFormatted = xpVal >= 1000
                        ? '${xpVal ~/ 1000},${(xpVal % 1000).toString().padLeft(3, '0')}'
                        : '$xpVal';

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Concentric Rank S Gauge with Animated Arc Sweep
                        SizedBox(
                          width: gaugeSize,
                          height: gaugeSize,
                          child: CustomPaint(
                            painter: _RankGaugePainter(progress: gaugeAnim.value),
                            child: Center(
                              child: Transform.scale(
                                scale: 0.86 + 0.14 * gaugeAnim.value,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'RANK',
                                      textDirection: TextDirection.ltr,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.8,
                                        color: OrixoColors.voltLime,
                                      ),
                                    ),
                                    Text(
                                      'S',
                                      textDirection: TextDirection.ltr,
                                      style: TextStyle(
                                        fontSize: gaugeSize >= 170 ? 56 : 44,
                                        height: 1.05,
                                        fontWeight: FontWeight.w900,
                                        color: OrixoColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'XP $xpFormatted',
                                      textDirection: TextDirection.ltr,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: OrixoColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: gap),

                        // 3 Staggered Stat Bento Cards
                        Row(
                          children: [
                            Expanded(
                              child: _StaggeredCardWrap(
                                progress: card1Anim.value,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        OrixoColors.voltLimeLight,
                                        OrixoColors.voltLimeDeep,
                                      ],
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x40C2FF0A),
                                        blurRadius: 18,
                                        offset: Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Column(
                                    children: [
                                      OrixoIcon(
                                        Icons.local_fire_department_rounded,
                                        size: 22,
                                        color: OrixoColors.textOnVolt,
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        '14',
                                        textDirection: TextDirection.ltr,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: OrixoColors.textOnVolt,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'روز متوالی',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xD9080B05),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StaggeredCardWrap(
                                progress: card2Anim.value,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF3B82F6),
                                        Color(0xFF2563EB),
                                      ],
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x442563EB),
                                        blurRadius: 18,
                                        offset: Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Column(
                                    children: [
                                      OrixoIcon(
                                        Icons.emoji_events_rounded,
                                        size: 22,
                                        color: Colors.white,
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        '+3 PR',
                                        textDirection: TextDirection.ltr,
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'رکورد جدید',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xE6FFFFFF),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StaggeredCardWrap(
                                progress: card3Anim.value,
                                child: const TactileCarbonCard(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 8),
                                  borderRadius: 20,
                                  child: Column(
                                    children: [
                                      OrixoIcon(
                                        Icons.bolt_rounded,
                                        size: 22,
                                        color: OrixoColors.voltLime,
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        '95%',
                                        textDirection: TextDirection.ltr,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: OrixoColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'پایبندی',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: OrixoColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StaggeredCardWrap extends StatelessWidget {
  const _StaggeredCardWrap({
    required this.progress,
    required this.child,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final op = progress.clamp(0.0, 1.0);
    return Opacity(
      opacity: op,
      child: Transform.translate(
        offset: Offset(0, (1.0 - progress) * 20),
        child: Transform.scale(
          scale: 0.90 + 0.10 * progress,
          child: child,
        ),
      ),
    );
  }
}

class _RankGaugePainter extends CustomPainter {
  const _RankGaugePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 8;
    final innerRadius = outerRadius - 20;

    final trackPaint = Paint()
      ..color = const Color(0x1CFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, outerRadius, trackPaint);
    canvas.drawCircle(center, innerRadius, trackPaint..strokeWidth = 11);

    if (progress <= 0.01) return;

    final limePaint = Paint()
      ..color = OrixoColors.voltLime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;

    final cobaltPaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      -math.pi / 2,
      math.pi * 1.45 * progress,
      false,
      limePaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerRadius),
      -math.pi / 2 + 0.12,
      math.pi * 1.18 * progress,
      false,
      cobaltPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RankGaugePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
