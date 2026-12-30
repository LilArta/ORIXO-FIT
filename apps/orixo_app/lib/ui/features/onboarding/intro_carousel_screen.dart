import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';

/// Clean 3-slide Persian Onboarding Carousel (Next -> Next -> Get Started -> Phone Login).
/// Matches the user's exact visual reference:
/// - Slide 1: Full-bleed athletic pull-up photo + "تمرین حرفه‌ای، بدون محدودیت"
/// - Slide 2: Full-bleed dark-slate nutrition bowls + "محاسبه دقیق، حتی برای غذاهای ایرانی"
/// - Slide 3: Live Rank S concentric gauge + 3 stat cards + "هر تمرین یک مرحله بالاتر"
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
    // Silent background pre-cache without cluttering the intro UI
    widget.controller.startSilentGenderPrecache();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    if (_slideIndex < _slides.length - 1) {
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _slides[_slideIndex];
    final isFirst = _slideIndex == 0;
    final isLast = _slideIndex == _slides.length - 1;

    return Scaffold(
      backgroundColor: OrixoColors.bgObsidian,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Swipeable Full-Bleed Hero Visuals
              PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  if (_slideIndex != index) {
                    setState(() => _slideIndex = index);
                  }
                },
                itemBuilder: (context, index) {
                  final asset = _slides[index].asset;
                  if (asset != null) {
                    return Image.asset(
                      asset,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    );
                  }
                  return const _RankShowcaseVisual();
                },
              ),

              // 2. Seamless Dark Bottom Gradient Mask for Crisp Typography
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.48, 0.65, 0.78, 1.0],
                      colors: [
                        Color(0x28060805),
                        Color(0x00060805),
                        Color(0xCC060805),
                        Color(0xFA060805),
                        Color(0xFF060805),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Bottom Story Content, Action Pills & Indicator Dots
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(),

                      // Glowing Pill Badge (e.g. ✨ تمرین هوشمند)
                      Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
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
                                color: const Color(0x66C2FF0A),
                                width: 1,
                              ),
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
                      const SizedBox(height: 14),

                      // Headline & Subtitle
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        child: Column(
                          key: ValueKey('copy_$_slideIndex'),
                          children: [
                            Text(
                              current.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                                height: 1.3,
                                color: OrixoColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              current.subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.6,
                                color: OrixoColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Dual Action Pills (RTL: Back on Right, Volt-Lime Next/Start on Left)
                      Row(
                        children: [
                          Expanded(
                            child: Opacity(
                              opacity: isFirst ? 0.45 : 1.0,
                              child: TactilePillButton(
                                key: const Key('intro_back_btn'),
                                height: 56,
                                onPressed: isFirst ? null : _goBack,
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
                          const SizedBox(width: 14),
                          Expanded(
                            child: TactileVoltButton(
                              key: const Key('intro_next_btn'),
                              height: 56,
                              borderRadius: 999,
                              onPressed: _goNext,
                              child: Row(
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
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Indicator Dots Below Buttons (Exact Match to Reference)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (i) {
                          final active = i == _slideIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 6.5,
                            width: active ? 28 : 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? OrixoColors.voltLime
                                  : const Color(0x3DFFFFFF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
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

/// Slide 3 Live Hero Visual: Concentric Volt-Lime & Cobalt Rank S Gauge + 3 Bento Stat Cards.
class _RankShowcaseVisual extends StatelessWidget {
  const _RankShowcaseVisual();

  @override
  Widget build(BuildContext context) {
    return CalorieRaysBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bottomReserve = (constraints.maxHeight * 0.36).clamp(170.0, 240.0);
            final availH = (constraints.maxHeight - bottomReserve - 24).clamp(180.0, 500.0);
            final gaugeSize = (availH * 0.52).clamp(124.0, 196.0);
            final gap = (availH * 0.06).clamp(12.0, 26.0);

            return Padding(
              padding: EdgeInsets.fromLTRB(22, 16, 22, bottomReserve),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: SizedBox(
                  width: (constraints.maxWidth - 44).clamp(280.0, 440.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Concentric Rank S Gauge
                      SizedBox(
                        width: gaugeSize,
                        height: gaugeSize,
                        child: CustomPaint(
                          painter: _RankGaugePainter(),
                          child: Center(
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
                                const Text(
                                  'XP 2,450',
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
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
                      SizedBox(height: gap),

              // 3 Stat Bento Cards (Streak Lime / PR Cobalt / Adherence Dark Carbon)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [OrixoColors.voltLimeLight, OrixoColors.voltLimeDeep],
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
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
                  const SizedBox(width: 10),
                  const Expanded(
                    child: TactileCarbonCard(
                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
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
                ],
              ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RankGaugePainter extends CustomPainter {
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
      math.pi * 1.45,
      false,
      limePaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerRadius),
      -math.pi / 2 + 0.12,
      math.pi * 1.18,
      false,
      cobaltPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
