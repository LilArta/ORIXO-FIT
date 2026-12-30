import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/orixo_theme.dart';

/// Concept 2 Glowing Dot-Matrix Backdrop for Step 2 (5-Digit OTP Verification):
/// Pure obsidian background with a softly radially-masked Volt-Lime dot grid
/// and subtle top radial glow — completely distinct from Step 1's athletic hero.
class AuthDotMatrixBackdrop extends StatelessWidget {
  const AuthDotMatrixBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: OrixoColors.bgObsidian,
            gradient: RadialGradient(
              center: Alignment(0.0, -0.58),
              radius: 0.92,
              colors: [
                Color(0x36C2FF0A),
                Color(0x161E2B0E),
                Color(0xFF060805),
              ],
            ),
          ),
          child: CustomPaint(
            painter: _DotMatrixPainter(),
          ),
        ),
      ),
    );
  }
}

class _DotMatrixPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 19.0;
    final center = Offset(size.width * 0.5, size.height * 0.25);
    final maxRx = size.width * 0.62;
    final maxRy = size.height * 0.44;
    final paint = Paint()..style = PaintingStyle.fill;

    for (double y = 12; y < size.height * 0.72; y += spacing) {
      for (double x = 12; x < size.width; x += spacing) {
        final nx = (x - center.dx) / maxRx;
        final ny = (y - center.dy) / maxRy;
        final d2 = nx * nx + ny * ny;
        if (d2 >= 1.0) continue;
        final falloff = math.pow(1.0 - d2, 1.55).toDouble();
        final alpha = (falloff * 0.26).clamp(0.0, 0.26);
        if (alpha < 0.015) continue;
        paint.color = OrixoColors.voltLime.withValues(alpha: alpha);
        canvas.drawCircle(Offset(x, y), 1.15, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Concept 1 Sculpted 3D Carbon Security Shield + Dual Expanding Volt-Lime Radar Waves
/// + Rotating Dashed Orbital Track with Glowing Orb.
/// Pauses continuous ticking automatically in `flutter_test` so `pumpAndSettle()` never stalls.
class AuthSecurityShieldRadar extends StatefulWidget {
  const AuthSecurityShieldRadar({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  State<AuthSecurityShieldRadar> createState() =>
      _AuthSecurityShieldRadarState();
}

class _AuthSecurityShieldRadarState extends State<AuthSecurityShieldRadar>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  double _elapsedSec = 0.0;

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    if (!_isWidgetTest) {
      _ticker = createTicker((elapsed) {
        if (!mounted) return;
        setState(() {
          _elapsedSec = elapsed.inMicroseconds / 1000000.0;
        });
      })
        ..start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final floatY = math.sin(_elapsedSec * 1.85) * (widget.compact ? 2.5 : 4.0);
    final orbitAngle = _elapsedSec * 0.52;
    final radar1 = (_elapsedSec / 2.8) % 1.0;
    final radar2 = ((_elapsedSec + 1.4) / 2.8) % 1.0;
    final stageSize = widget.compact ? 84.0 : 122.0;
    final badgeSize = widget.compact ? 50.0 : 64.0;
    final iconSize = widget.compact ? 24.0 : 30.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: stageSize,
      height: stageSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Radar waves + dashed orbit track + rotating glowing orb
          CustomPaint(
            size: Size(stageSize, stageSize),
            painter: _RadarOrbitPainter(
              radar1: radar1,
              radar2: radar2,
              orbitAngle: orbitAngle,
            ),
          ),

          // Sculpted 3D Carbon Security Shield Badge
          Transform.translate(
            offset: Offset(0, floatY),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.compact ? 16 : 20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A2215), Color(0xFF090C07)],
                ),
                border: Border.all(
                  color: const Color(0x7CC2FF0A),
                  width: 1.4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xD9000000),
                    offset: Offset(0, 10),
                    blurRadius: 22,
                  ),
                  BoxShadow(
                    color: Color(0x38C2FF0A),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Center(
                child: OrixoIcon(
                  Icons.verified_user_outlined,
                  size: iconSize,
                  color: OrixoColors.voltLime,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarOrbitPainter extends CustomPainter {
  const _RadarOrbitPainter({
    required this.radar1,
    required this.radar2,
    required this.orbitAngle,
  });

  final double radar1;
  final double radar2;
  final double orbitAngle;

  void _drawRadarWave(Canvas canvas, Offset center, double maxR, double t) {
    final eased = Curves.easeOutCubic.transform(t);
    final radius = maxR * 0.52 + eased * (maxR * 0.46);
    final opacity = (1.0 - eased).clamp(0.0, 1.0) * 0.52;
    if (opacity <= 0.01) return;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = OrixoColors.voltLime.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2;

    // 1. Two staggered expanding Volt-Lime radar waves
    _drawRadarWave(canvas, center, maxR, radar1);
    _drawRadarWave(canvas, center, maxR, radar2);

    // 2. Dashed circular orbital track
    final orbitRadius = maxR * 0.81;
    const segments = 30;
    const step = (math.pi * 2) / segments;
    final dashPaint = Paint()
      ..color = const Color(0x28FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (int i = 0; i < segments; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: orbitRadius),
        orbitAngle + i * step,
        step * 0.45,
        false,
        dashPaint,
      );
    }

    // 3. Glowing Volt-Lime orbital satellite dot
    final orbX = center.dx + math.cos(orbitAngle - math.pi / 2) * orbitRadius;
    final orbY = center.dy + math.sin(orbitAngle - math.pi / 2) * orbitRadius;
    final orbPos = Offset(orbX, orbY);

    canvas.drawCircle(
      orbPos,
      9.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            OrixoColors.voltLime.withValues(alpha: 0.65),
            OrixoColors.voltLime.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: orbPos, radius: 9.5)),
    );
    canvas.drawCircle(
      orbPos,
      4.2,
      Paint()..color = OrixoColors.voltLime,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarOrbitPainter oldDelegate) =>
      oldDelegate.radar1 != radar1 ||
      oldDelegate.radar2 != radar2 ||
      oldDelegate.orbitAngle != orbitAngle;
}
