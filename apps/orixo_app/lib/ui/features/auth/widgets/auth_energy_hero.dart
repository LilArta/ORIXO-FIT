import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/layout/orixo_safe_insets.dart';
import '../../../core/theme/orixo_theme.dart';
import 'auth_otp_hero.dart';

/// Unified Glowing Dot-Matrix Backdrop with subtle inverse tilt parallax for Stage 1.
class _ParallaxDotMatrixBackdrop extends StatelessWidget {
  const _ParallaxDotMatrixBackdrop({
    required this.tiltX,
    required this.tiltY,
  });

  final double tiltX;
  final double tiltY;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.scale(
        scale: 1.04,
        child: Transform.translate(
          offset: Offset(-tiltX * 8.0, -tiltY * 6.0),
          child: const AuthDotMatrixBackdrop(),
        ),
      ),
    );
  }
}

/// Manages silky 60-120fps organic idle drift + spring-damped gyroscope & mouse parallax
/// for the Auth screen's 3D Athletic Hero Backdrop and 4 Spatial Floating Frosted-Glass Pills.
/// Automatically pauses continuous ticking in `flutter_test` so `pumpAndSettle()` never stalls.
class AuthParallaxHost extends StatefulWidget {
  const AuthParallaxHost({
    super.key,
    required this.topOffset,
    required this.dimPills,
    required this.child,
  });

  final double topOffset;
  final bool dimPills;
  final Widget child;

  @override
  State<AuthParallaxHost> createState() => _AuthParallaxHostState();
}

class _AuthParallaxHostState extends State<AuthParallaxHost>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  VoidCallback? _removeGyroListener;

  double _elapsedSec = 0.0;
  double _targetTiltX = 0.0;
  double _targetTiltY = 0.0;
  double _smoothTiltX = 0.0;
  double _smoothTiltY = 0.0;

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _removeGyroListener = listenForWebGyroTilt((nx, ny) {
      _targetTiltX = nx.clamp(-1.0, 1.0);
      _targetTiltY = ny.clamp(-1.0, 1.0);
    });

    if (!_isWidgetTest) {
      _ticker = createTicker((elapsed) {
        if (!mounted) return;
        _elapsedSec = elapsed.inMicroseconds / 1000000.0;
        _smoothTiltX += (_targetTiltX - _smoothTiltX) * 0.085;
        _smoothTiltY += (_targetTiltY - _smoothTiltY) * 0.085;
        setState(() {});
      })
        ..start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _removeGyroListener?.call();
    super.dispose();
  }

  void _onHover(PointerEvent event, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    _targetTiltX = ((event.localPosition.dx / size.width) * 2.0 - 1.0)
        .clamp(-1.0, 1.0);
    _targetTiltY = ((event.localPosition.dy / size.height) * 2.0 - 1.0)
        .clamp(-1.0, 1.0);
  }

  void _onExit(PointerEvent _) {
    _targetTiltX = 0.0;
    _targetTiltY = 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return MouseRegion(
          onHover: (e) => _onHover(e, size),
          onExit: _onExit,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Layer 0: Unified Glowing Dot-Matrix Backdrop (matches Stage 2 OTP!)
              Positioned.fill(
                child: _ParallaxDotMatrixBackdrop(
                  tiltX: _smoothTiltX,
                  tiltY: _smoothTiltY,
                ),
              ),

              // Layer 1: 4 Spatial Floating Frosted-Glass Pills — safely below Dynamic Island,
              // well separated above the greeting, and staying alive during Focus Mode!
              Positioned(
                top: widget.topOffset,
                left: 0,
                right: 0,
                height: 175,
                child: IgnorePointer(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 260),
                        opacity: widget.dimPills ? 0.25 : 1.0,
                        child: _SpatialFloatingPillsLayer(
                          t: _elapsedSec,
                          tiltX: _smoothTiltX,
                          tiltY: _smoothTiltY,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Layer 2+: Foreground Auth Card, Back Button & SMS Banner
              widget.child,
            ],
          ),
        );
      },
    );
  }
}

enum _PillTheme { lime, glass, indigo }

class _SpatialFloatingPillsLayer extends StatelessWidget {
  const _SpatialFloatingPillsLayer({
    required this.t,
    required this.tiltX,
    required this.tiltY,
  });

  final double t;
  final double tiltX;
  final double tiltY;

  static const _pills = [
    (
      icon: Icons.auto_awesome_rounded,
      label: 'شروع تحول بدنی',
      theme: _PillTheme.lime,
      top: 0.0,
      alignLeft: true,
      insetX: 20.0,
      depth: 22.0,
      ax: 12.0,
      ay: 5.5,
      fx: 0.72,
      fy: 0.95,
      phase: 0.0,
      baseRot: -0.048,
    ),
    (
      icon: Icons.bolt_rounded,
      label: 'تمرین هوشمند 3D',
      theme: _PillTheme.glass,
      top: 42.0,
      alignLeft: false,
      insetX: 20.0,
      depth: 17.0,
      ax: 14.0,
      ay: 4.5,
      fx: 0.58,
      fy: 0.82,
      phase: 1.7,
      baseRot: 0.042,
    ),
    (
      icon: Icons.local_fire_department_rounded,
      label: 'چالش و ارتقای سطح',
      theme: _PillTheme.indigo,
      top: 86.0,
      alignLeft: true,
      insetX: 24.0,
      depth: 26.0,
      ax: 11.0,
      ay: 6.0,
      fx: 0.66,
      fy: 0.78,
      phase: 3.1,
      baseRot: -0.032,
    ),
    (
      icon: Icons.workspace_premium_rounded,
      label: 'برنامه اختصاصی مربی',
      theme: _PillTheme.glass,
      top: 124.0,
      alignLeft: false,
      insetX: 26.0,
      depth: 14.0,
      ax: 10.0,
      ay: 4.0,
      fx: 0.52,
      fy: 0.90,
      phase: 4.5,
      baseRot: 0.028,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: _pills.map((p) {
        final idleX = math.sin(t * p.fx + p.phase) * p.ax;
        final idleY = math.cos(t * p.fy + p.phase) * p.ay;
        final dx = idleX + tiltX * p.depth;
        final dy = idleY + tiltY * (p.depth * 0.52);
        final rot = p.baseRot +
            math.sin(t * 0.6 + p.phase) * 0.022 +
            tiltX * 0.06;

        return Positioned(
          top: p.top,
          left: p.alignLeft ? p.insetX : null,
          right: p.alignLeft ? null : p.insetX,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.rotate(
              angle: rot,
              child: _FrostedFloatingPill(
                icon: p.icon,
                label: p.label,
                theme: p.theme,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _FrostedFloatingPill extends StatelessWidget {
  const _FrostedFloatingPill({
    required this.icon,
    required this.label,
    required this.theme,
  });

  final IconData icon;
  final String label;
  final _PillTheme theme;

  @override
  Widget build(BuildContext context) {
    final (gradColors, borderColor, textColor, iconColor, glowColor) =
        switch (theme) {
      _PillTheme.lime => (
          const [Color(0x36C2FF0A), Color(0xBC10160C)],
          const Color(0x78C2FF0A),
          OrixoColors.voltLime,
          OrixoColors.voltLime,
          const Color(0x2EC2FF0A),
        ),
      _PillTheme.indigo => (
          const [Color(0x3D7B7EF8), Color(0xC40E101A)],
          const Color(0x787B7EF8),
          const Color(0xFFD9DBFF),
          const Color(0xFF9EA0FF),
          const Color(0x337B7EF8),
        ),
      _PillTheme.glass => (
          const [Color(0x22FFFFFF), Color(0xC80E120C)],
          const Color(0x34FFFFFF),
          OrixoColors.textPrimary,
          OrixoColors.voltLime,
          const Color(0x18FFFFFF),
        ),
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradColors,
            ),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: [
              const BoxShadow(
                color: Color(0x88000000),
                offset: Offset(0, 8),
                blurRadius: 18,
              ),
              BoxShadow(
                color: glowColor,
                blurRadius: 14,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OrixoIcon(icon, size: 14, color: iconColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
