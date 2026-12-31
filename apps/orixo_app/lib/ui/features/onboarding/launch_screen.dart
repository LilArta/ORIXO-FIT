import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/figma_onboarding_tokens.dart';

/// Screen 00 (`1:25`) — `00 / orixofit · Launch`
/// Faithfully implements the Figma Launch frame and its 6-stage
/// `orixofit / Loading progress` component (`1:331`: 0%, 18%, 42%, 68%, 88%, 100%).
class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progressCtrl;
  late final AnimationController _beaconCtrl;
  Timer? _navTimer;
  bool _navigated = false;

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  static const _stages = [
    (percent: 0, status: 'در حال آماده‌سازی...'),
    (percent: 18, status: 'آماده‌سازی فضای تمرین'),
    (percent: 42, status: 'مرتب‌سازی مسیر تغذیه'),
    (percent: 68, status: 'آماده‌سازی همراه هوشمند'),
    (percent: 88, status: 'آخرین جزئیات تجربهٔ تو'),
    (percent: 100, status: 'آماده‌ایم. بزن بریم!'),
  ];

  @override
  void initState() {
    super.initState();

    // Silent background gender asset pre-cache
    widget.controller.startSilentGenderPrecache();

    _progressCtrl = AnimationController(
      vsync: this,
      duration: _isWidgetTest
          ? const Duration(milliseconds: 240)
          : const Duration(milliseconds: 3600),
    );

    _beaconCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    );
    if (!_isWidgetTest) {
      _beaconCtrl.repeat();
    }

    _progressCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_navigated) {
        _navTimer = Timer(
          _isWidgetTest
              ? const Duration(milliseconds: 40)
              : const Duration(milliseconds: 480),
          _navigateNext,
        );
      }
    });

    // Brief 0% hold matching Figma `AFTER_TIMEOUT: 0.45s`
    _navTimer = Timer(
      _isWidgetTest
          ? const Duration(milliseconds: 20)
          : const Duration(milliseconds: 420),
      () {
        if (mounted) _progressCtrl.forward();
      },
    );
  }

  void _navigateNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    widget.controller.markLaunchSeen();
    if (widget.controller.isCurrentUserSuspended) {
      context.go('/suspended');
    } else if (widget.controller.isAuthenticated) {
      context.go(
        widget.controller.isOnboardingComplete ? '/dashboard' : '/profile-setup',
      );
    } else if (widget.controller.introSeen) {
      context.go('/auth');
    } else {
      context.go('/intro');
    }
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _progressCtrl.dispose();
    _beaconCtrl.dispose();
    super.dispose();
  }

  int _stageIndexFor(double progress) {
    final pct = (progress * 100).round();
    if (pct >= 100) return 5;
    if (pct >= 88) return 4;
    if (pct >= 68) return 3;
    if (pct >= 42) return 2;
    if (pct >= 18) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final safe = OrixoSafeMetrics.of(context);
    final mq = MediaQuery.sizeOf(context);
    final h = mq.height;
    // Reference Figma 390×844 layout adapted responsively to any viewport height
    final overlineTop = (safe.top + 36.0).clamp(48.0, h * 0.14);
    final bottomPad = (safe.bottom + 36.0).clamp(32.0, 76.0);

    return Scaffold(
      backgroundColor: FigmaOrixoColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SizedBox.expand(
            child: Column(
              children: [
                SizedBox(height: overlineTop),

                // Top Overline (`30,92 330x12`)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Text(
                    'ORIXOFIT  /  PERFORMANCE',
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: FigmaOrixoType.sf(
                      size: 10,
                      weight: FontWeight.w400,
                      color: FigmaOrixoColors.overline,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),

                // Center Emblem + Ambient Radial Glow + Precision Orbits
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final emblemSize = math
                            .min(350.0,
                                math.min(constraints.maxWidth - 20, constraints.maxHeight))
                            .clamp(220.0, 350.0);
                        final scale = emblemSize / 350.0;
                        return SizedBox(
                          width: emblemSize,
                          height: emblemSize,
                          child: AnimatedBuilder(
                            animation: _beaconCtrl,
                            builder: (context, child) {
                              return CustomPaint(
                                painter: _LaunchOrbitPainter(
                                  beaconPhase: _beaconCtrl.value,
                                ),
                                child: child,
                              );
                            },
                            child: Center(
                              child: Image.asset(
                                FigmaOrixoAssets.brandSymbol,
                                key: const Key('launch_brand_symbol'),
                                width: 124 * scale,
                                height: 124 * scale,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Bottom `Loading / Animated progress` (`30,619 330x118`)
                Padding(
                  padding: EdgeInsets.fromLTRB(30, 0, 30, bottomPad),
                  child: AnimatedBuilder(
                    animation: _progressCtrl,
                    builder: (context, _) {
                      final value = _progressCtrl.value.clamp(0.0, 1.0);
                      final pct = (value * 100).round();
                      final stageIdx = _stageIndexFor(value);
                      final stage = _stages[stageIdx];

                      final dot0Active = true; // Active from 0%
                      final dot1Active = pct >= 42;
                      final dot2Active = pct >= 88;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Row 1: Right Status (RTL) + Left Percent (LTR)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(
                                  width: 62,
                                  child: Text(
                                    '$pct%',
                                    textAlign: TextAlign.left,
                                    style: FigmaOrixoType.sf(
                                      size: 14,
                                      weight: FontWeight.w600,
                                      color: FigmaOrixoColors.textMuted,
                                      height: 20 / 14,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    stage.status,
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                    style: FigmaOrixoType.modam(
                                      size: 14,
                                      weight: FontWeight.w400,
                                      color: FigmaOrixoColors.textSecondary,
                                      height: 20 / 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Row 2: Track (`3px`, `#19202C`) + Fill (`#2563EB`) + Leading Light (`4×5`, `#A7C6FF`)
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final trackW = constraints.maxWidth;
                              final fillW =
                                  (trackW * value).clamp(1.0, trackW);
                              final lightLeft =
                                  (fillW - 3.0).clamp(0.0, trackW - 4.0);
                              return SizedBox(
                                height: 5,
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      Container(
                                        width: trackW,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: FigmaOrixoColors.progressTrack,
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      Container(
                                        width: fillW,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: FigmaOrixoColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      if (value > 0.01)
                                        Positioned(
                                          left: lightLeft,
                                          child: Container(
                                            width: 4,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              color:
                                                  FigmaOrixoColors.leadingLight,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Color(0x99A7C6FF),
                                                  blurRadius: 6,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 14),

                          // Row 3: 3 Phase labels with stage dots (Right: تمرین, Center: تغذیه, Left: هوشمند)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _LaunchStageItem(
                                  label: 'هوشمند',
                                  active: dot2Active,
                                ),
                                _LaunchStageItem(
                                  label: 'تغذیه',
                                  active: dot1Active,
                                ),
                                _LaunchStageItem(
                                  label: 'تمرین',
                                  active: dot0Active,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Row 4: Bottom Detail Tagline
                          Text(
                            'ساخته‌شده برای نسخهٔ بهتر تو',
                            textAlign: TextAlign.center,
                            style: FigmaOrixoType.modam(
                              size: 14,
                              weight: FontWeight.w400,
                              color: FigmaOrixoColors.textMuted,
                              height: 20 / 14,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LaunchStageItem extends StatelessWidget {
  const _LaunchStageItem({
    required this.label,
    required this.active,
  });

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              textDirection: TextDirection.rtl,
              overflow: TextOverflow.ellipsis,
              style: FigmaOrixoType.modam(
                size: 12,
                weight: FontWeight.w400,
                color: FigmaOrixoColors.textMuted,
                height: 18 / 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? FigmaOrixoColors.primary
                  : FigmaOrixoColors.stageDotInactive,
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints exact Launch center ambient radial glow, dual precision orbits (292 & 232),
/// 4 cardinal precision ticks, and the orbiting `#528BFF` 5px beacon.
class _LaunchOrbitPainter extends CustomPainter {
  const _LaunchOrbitPainter({required this.beaconPhase});

  final double beaconPhase;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final center = Offset(cx, cy);
    final s = size.width / 350.0;

    // 1. Ambient blue radial gradient (`350×350`, `#2563EB@0.15` -> `#000000@0.00`)
    final glowRect = Rect.fromCircle(center: center, radius: 175 * s);
    final glowPaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0x262563EB), // 0.15 alpha
          Color(0x00000000), // 0.00 alpha
        ],
      ).createShader(glowRect);
    canvas.drawCircle(center, 175 * s, glowPaint);

    // 2. Orbit 292 (`op=0.50`, stroke `#142039`, w=1)
    final rOuter = 146 * s;
    canvas.drawCircle(
      center,
      rOuter,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = FigmaOrixoColors.orbitStroke.withValues(alpha: 0.50),
    );

    // 3. Orbit 232 (`op=0.75`, stroke `#142039`, w=1)
    final rInner = 116 * s;
    canvas.drawCircle(
      center,
      rInner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = FigmaOrixoColors.orbitStroke.withValues(alpha: 0.75),
    );

    // 4. 4 Precision cardinal marks (`#2A3F68`, 12×1 / 1×12)
    final tickPaint = Paint()
      ..color = FigmaOrixoColors.precisionMark
      ..style = PaintingStyle.fill;
    final tickLen = 12 * s;
    // Left
    canvas.drawRect(
      Rect.fromLTWH(cx - rOuter - 1 * s, cy - 0.5, tickLen, 1),
      tickPaint,
    );
    // Right
    canvas.drawRect(
      Rect.fromLTWH(cx + rOuter - tickLen + 1 * s, cy - 0.5, tickLen, 1),
      tickPaint,
    );
    // Top
    canvas.drawRect(
      Rect.fromLTWH(cx - 0.5, cy - rOuter - 1 * s, 1, tickLen),
      tickPaint,
    );
    // Bottom
    canvas.drawRect(
      Rect.fromLTWH(cx - 0.5, cy + rOuter - tickLen + 1 * s, 1, tickLen),
      tickPaint,
    );

    // 5. Orbit beacon (`5×5`, `#528BFF`), starting at Figma top-right `(306, 228)` ≈ -38.8°
    final angle = -0.68 + beaconPhase * math.pi * 2;
    final bx = cx + math.cos(angle) * rOuter;
    final by = cy + math.sin(angle) * rOuter;
    canvas.drawCircle(
      Offset(bx, by),
      2.5 * s,
      Paint()..color = FigmaOrixoColors.orbitBeacon,
    );
  }

  @override
  bool shouldRepaint(covariant _LaunchOrbitPainter oldDelegate) =>
      oldDelegate.beaconPhase != beaconPhase;
}
