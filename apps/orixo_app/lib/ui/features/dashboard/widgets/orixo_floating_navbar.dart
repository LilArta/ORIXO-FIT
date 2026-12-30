import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/orixo_theme.dart';
import '../../../core/widgets/orixo_motion.dart';

class OrixoNavTabItem {
  const OrixoNavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.keyName,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String keyName;
}

/// Two-Piece Floating Bottom Navigation Dock:
/// - LEFT: Sculpted Tactile Carbon 3D rounded pill containing all 4 tabs
///   (in Persian RTL order: خانه on right → باشگاه → مأموریت → پروفایل on left),
///   with a mathematically exact subtle top-edge concave curve directly beneath
///   the parabolic sliding glowing Volt-Lime orb on EVERY tab (including edge tabs!).
/// - RIGHT (detached by 12px): Circular floating Volt-Lime `+` action button.
class OrixoFloatingNavbar extends StatefulWidget {
  const OrixoFloatingNavbar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.onCenterFabTap,
  }) : assert(items.length == 4, 'OrixoFloatingNavbar expects exactly 4 tabs');

  final List<OrixoNavTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onCenterFabTap;

  @override
  State<OrixoFloatingNavbar> createState() => _OrixoFloatingNavbarState();
}

class _OrixoFloatingNavbarState extends State<OrixoFloatingNavbar>
    with TickerProviderStateMixin {
  late final AnimationController _travelCtrl;
  late final AnimationController _rippleCtrl;
  late final AnimationController _fabCtrl;

  int _fromIndex = 0;
  int _toIndex = 0;

  static const double _barHeight = 62.0;
  static const double _topOrbSpace = 16.0;
  static const double _fabSize = 62.0;
  static const double _pillInnerPadX = 18.0;
  static const double _pillCornerRadius = 31.0; // Full stadium semicircle ends!

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.selectedIndex;
    _toIndex = widget.selectedIndex;

    _travelCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
      value: 1.0,
    );
    _fabCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      value: 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant OrixoFloatingNavbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _fromIndex = oldWidget.selectedIndex;
      _toIndex = widget.selectedIndex;
      _travelCtrl.forward(from: 0.0);
      _rippleCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _travelCtrl.dispose();
    _rippleCtrl.dispose();
    _fabCtrl.dispose();
    super.dispose();
  }

  /// Exact visual X center of tab [index] inside the 4-tab pill of width [pillW].
  double _slotCenterX(int index, double pillW, bool isRtl) {
    final innerW = pillW - _pillInnerPadX * 2;
    final slotW = innerW / 4.0;
    final visualSlot = isRtl ? (3 - index) : index;
    return _pillInnerPadX + slotW * (visualSlot.clamp(0, 3) + 0.5);
  }

  void _handleFabTap() {
    _fabCtrl.forward(from: 0.0);
    widget.onCenterFabTap();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      // Explicit LTR outer row so: LEFT = 4-tab pill, RIGHT = detached Volt-Lime `+` button!
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          height: _barHeight + _topOrbSpace,
          width: double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // LEFT: 4-Tab Sculpted Carbon Pill with Perfectly Aligned Top Curve & Sliding Glowing Orb
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pillW = constraints.maxWidth;
                    return AnimatedBuilder(
                      animation: Listenable.merge([_travelCtrl, _rippleCtrl]),
                      builder: (context, _) {
                        final travelT =
                            Curves.easeInOutCubic.transform(_travelCtrl.value);
                        final fromX = _slotCenterX(_fromIndex, pillW, isRtl);
                        final toX = _slotCenterX(_toIndex, pillW, isRtl);
                        final dotX = fromX + (toX - fromX) * travelT;

                        // Smooth parabolic arc when gliding between tabs
                        final span = (_toIndex - _fromIndex).abs();
                        final liftMax = span >= 2 ? 12.0 : 7.5;
                        final arcOffset = -math.sin(travelT * math.pi) * liftMax;
                        final dotY = _topOrbSpace + 1.5 + arcOffset;

                        // Mid-flight liquid stretch
                        final flightEnergy = math.sin(travelT * math.pi);
                        final dotScaleX = 1.0 + flightEnergy * 0.62;
                        final dotScaleY = 1.0 - flightEnergy * 0.16;

                        // Landing ripple
                        final rippleProgress =
                            ((_rippleCtrl.value - 0.35) / 0.65).clamp(0.0, 1.0);

                        // Dimple smoothly follows the orb and settles directly under it!
                        final dimpleX = dotX;
                        final dimpleDepth =
                            6.0 * (0.45 + 0.55 * (1.0 - flightEnergy));

                        return Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            // 1. Sculpted Carbon Pill with Exact Centered Top-Edge Curve
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: _barHeight,
                              child: CustomPaint(
                                painter: _FourTabCurvedPillPainter(
                                  cornerRadius: _pillCornerRadius,
                                  dimpleX: dimpleX,
                                  dimpleDepth: dimpleDepth,
                                ),
                              ),
                            ),

                            // 2. Parabolic Gliding Glowing Volt-Lime Orb + Landing Ripple
                            Positioned(
                              left: dotX - 20,
                              top: dotY - 20,
                              width: 40,
                              height: 40,
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _GlowingOrbPainter(
                                    scaleX: dotScaleX,
                                    scaleY: dotScaleY,
                                    rippleProgress: _travelCtrl.isCompleted
                                        ? 0.0
                                        : rippleProgress,
                                  ),
                                ),
                              ),
                            ),

                            // 3. Four Tab Icon Slots (restored to app Directionality for RTL order)
                            Positioned(
                              left: _pillInnerPadX,
                              right: _pillInnerPadX,
                              bottom: 0,
                              height: _barHeight,
                              child: Directionality(
                                textDirection: isRtl
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                child: Row(
                                  children: List.generate(4, (i) {
                                    return Expanded(
                                      child: _NavbarIconSlot(
                                        key: Key(widget.items[i].keyName),
                                        item: widget.items[i],
                                        selected: widget.selectedIndex == i,
                                        onTap: () => widget.onSelect(i),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(width: 12),

              // RIGHT: Detached Circular Volt-Lime `+` Action Button
              AnimatedBuilder(
                animation: _fabCtrl,
                builder: (context, _) {
                  final fabPulse = math.sin(
                    Curves.easeOutCubic.transform(_fabCtrl.value) * math.pi,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 1),
                    child: OrixoBounceTap(
                      pressedScale: 0.90,
                      child: Transform.scale(
                        scale: 1.0 + fabPulse * 0.09,
                        child: GestureDetector(
                          key: const Key('navbar_center_fab'),
                          onTap: _handleFabTap,
                          child: Container(
                            width: _fabSize,
                            height: _fabSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  OrixoColors.voltLimeLight,
                                  OrixoColors.voltLimeDeep,
                                ],
                              ),
                              border: Border.all(
                                color: const Color(0x66FFFFFF),
                                width: 1.0,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x5CC2FF0A),
                                  blurRadius: 18,
                                  offset: Offset(0, 5),
                                ),
                                BoxShadow(
                                  color: Color(0xC0000000),
                                  blurRadius: 14,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Transform.rotate(
                                angle: fabPulse * (math.pi / 4),
                                child: const OrixoIcon(
                                  Icons.add_rounded,
                                  size: 30,
                                  color: OrixoColors.textOnVolt,
                                  bold: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavbarIconSlot extends StatelessWidget {
  const _NavbarIconSlot({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final OrixoNavTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: item.label,
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutBack,
            transform: Matrix4.translationValues(0, selected ? 2.5 : 0.0, 0),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              scale: selected ? 1.14 : 1.0,
              child: OrixoIcon(
                selected ? item.activeIcon : item.icon,
                size: 24,
                color: selected ? OrixoColors.voltLime : OrixoColors.textMuted,
                bold: selected,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the 4-tab rounded Tactile Carbon 3D pill with a mathematically centered
/// concave top-edge curve directly beneath the active glowing orb for ALL 4 tabs
/// (zero edge-clamping distortion on Home or Profile!).
class _FourTabCurvedPillPainter extends CustomPainter {
  const _FourTabCurvedPillPainter({
    required this.cornerRadius,
    required this.dimpleX,
    required this.dimpleDepth,
  });

  final double cornerRadius;
  final double dimpleX;
  final double dimpleDepth;

  Path _buildPillPath(Size size) {
    final w = size.width;
    final h = size.height;
    final r = math.min(cornerRadius, h / 2.0);

    // Compact dimple width sits cleanly inside [r, w - r] on full stadium pill for ALL 4 icons
    const dimpleHalfW = 15.5;
    final minX = r + dimpleHalfW + 0.5;
    final maxX = w - r - dimpleHalfW - 0.5;
    final cx = dimpleX.clamp(minX, maxX);

    final path = Path()..moveTo(r, 0);

    // Top edge with centered smooth concave dimple directly under the active dot
    path.lineTo(cx - dimpleHalfW, 0);
    path.cubicTo(
      cx - dimpleHalfW * 0.48,
      0,
      cx - dimpleHalfW * 0.40,
      dimpleDepth,
      cx,
      dimpleDepth,
    );
    path.cubicTo(
      cx + dimpleHalfW * 0.40,
      dimpleDepth,
      cx + dimpleHalfW * 0.48,
      0,
      cx + dimpleHalfW,
      0,
    );

    // Full smooth semicircular right endcap
    path.lineTo(w - r, 0);
    path.arcToPoint(
      Offset(w - r, h),
      radius: Radius.circular(r),
      clockwise: true,
    );

    // Bottom edge & full smooth semicircular left endcap
    path.lineTo(r, h);
    path.arcToPoint(
      Offset(r, 0),
      radius: Radius.circular(r),
      clockwise: true,
    );

    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildPillPath(size);

    // Deep soft floating drop shadow
    canvas.drawShadow(path, const Color(0xE6000000), 18, true);

    // Sculpted Tactile Carbon 3D surface fill
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A2016), Color(0xFF0C100A)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fillPaint);

    // Crisp subtle top-lit rim border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x3AC2FF0A), Color(0x14FFFFFF)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _FourTabCurvedPillPainter oldDelegate) =>
      oldDelegate.dimpleX != dimpleX || oldDelegate.dimpleDepth != dimpleDepth;
}

class _GlowingOrbPainter extends CustomPainter {
  const _GlowingOrbPainter({
    required this.scaleX,
    required this.scaleY,
    required this.rippleProgress,
  });

  final double scaleX;
  final double scaleY;
  final double rippleProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Landing expanding halo ripple
    if (rippleProgress > 0.01 && rippleProgress < 0.99) {
      final p = Curves.easeOutCubic.transform(rippleProgress);
      final r = 4.0 + p * 14.0;
      final alpha = (1.0 - p) * 0.55;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = OrixoColors.voltLime.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // Soft ambient Volt-Lime glow aura
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          OrixoColors.voltLime.withValues(alpha: 0.54),
          OrixoColors.voltLime.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 13));
    canvas.drawCircle(center, 13, glowPaint);

    // Stretched liquid glowing orb core
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scaleX, scaleY);
    canvas.drawCircle(
      Offset.zero,
      3.9,
      Paint()..color = OrixoColors.voltLime,
    );
    canvas.drawCircle(
      const Offset(-0.8, -0.8),
      1.4,
      Paint()..color = const Color(0xCCFFFFFF),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlowingOrbPainter oldDelegate) =>
      oldDelegate.scaleX != scaleX ||
      oldDelegate.scaleY != scaleY ||
      oldDelegate.rippleProgress != rippleProgress;
}
