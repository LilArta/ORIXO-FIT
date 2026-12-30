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

/// Floating Curved-Notch Bottom Navigation Bar (Video 2 choreography in Theme 4 Tactile Carbon 3D):
/// - Sculpted carbon pill dock with smooth U-shaped center cradle for the elevated Volt-Lime `+` FAB.
/// - Subtle concave top-edge dimple resting beneath the active glowing Volt-Lime orb.
/// - Smooth parabolic gliding orb with mid-flight liquid stretch + landing halo ripple when switching tabs.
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

  static const double _barHeight = 66.0;
  static const double _topProtrusion = 20.0;
  static const double _centerGap = 78.0;
  static const double _fabSize = 56.0;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.selectedIndex;
    _toIndex = widget.selectedIndex;

    _travelCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
      value: 1.0,
    );
    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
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

  double _slotCenterX(int index, double totalWidth, bool isRtl) {
    final sideW = (totalWidth - _centerGap) / 2.0;
    final slotW = sideW / 2.0;
    // Left-to-right visual positions
    final ltrCenters = [
      slotW * 0.5,
      slotW * 1.5,
      sideW + _centerGap + slotW * 0.5,
      sideW + _centerGap + slotW * 1.5,
    ];
    final visualSlot = isRtl ? (3 - index) : index;
    return ltrCenters[visualSlot.clamp(0, 3)];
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
      child: SizedBox(
        height: _barHeight + _topProtrusion,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;

            return AnimatedBuilder(
              animation: Listenable.merge([_travelCtrl, _rippleCtrl, _fabCtrl]),
              builder: (context, _) {
                final travelT =
                    Curves.easeInOutCubic.transform(_travelCtrl.value);
                final fromX = _slotCenterX(_fromIndex, w, isRtl);
                final toX = _slotCenterX(_toIndex, w, isRtl);
                final dotX = fromX + (toX - fromX) * travelT;

                // Arc higher when leaping across the center `+` notch
                final crossesCenter = (_fromIndex < 2) != (_toIndex < 2);
                final liftMax = crossesCenter ? 15.0 : 8.5;
                final arcOffset = -math.sin(travelT * math.pi) * liftMax;
                final dotBaseY = _topProtrusion + 3.0;
                final dotY = dotBaseY + arcOffset;

                // Mid-flight liquid stretch
                final flightEnergy = math.sin(travelT * math.pi);
                final dotScaleX = 1.0 + flightEnergy * 0.65;
                final dotScaleY = 1.0 - flightEnergy * 0.16;

                // Landing halo ripple (fires as dot arrives)
                final rippleProgress =
                    ((_rippleCtrl.value - 0.35) / 0.65).clamp(0.0, 1.0);

                // Smoothly morph dimple depth at destination as orb settles
                final dimpleStrength =
                    Curves.easeOutCubic.transform(travelT);

                // Center FAB spin/bounce impulse
                final fabPulse =
                    math.sin(Curves.easeOutCubic.transform(_fabCtrl.value) * math.pi);

                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    // 1. Custom Curved-Notch Sculpted Carbon Bar + Active Dimple
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: _barHeight,
                      child: CustomPaint(
                        painter: _CurvedDockPainter(
                          activeDimpleX: toX,
                          dimpleDepth: 5.5 * dimpleStrength,
                        ),
                      ),
                    ),

                    // 2. Gliding Glowing Volt-Lime Orb + Landing Ripple Ring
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
                            rippleProgress:
                                _travelCtrl.isCompleted ? 0.0 : rippleProgress,
                          ),
                        ),
                      ),
                    ),

                    // 3. Four Tab Buttons (2 on each side of the center cradle)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: _barHeight,
                      child: Row(
                        children: [
                          Expanded(
                            child: _NavbarIconSlot(
                              key: Key(widget.items[0].keyName),
                              item: widget.items[0],
                              selected: widget.selectedIndex == 0,
                              onTap: () => widget.onSelect(0),
                            ),
                          ),
                          Expanded(
                            child: _NavbarIconSlot(
                              key: Key(widget.items[1].keyName),
                              item: widget.items[1],
                              selected: widget.selectedIndex == 1,
                              onTap: () => widget.onSelect(1),
                            ),
                          ),
                          const SizedBox(width: _centerGap),
                          Expanded(
                            child: _NavbarIconSlot(
                              key: Key(widget.items[2].keyName),
                              item: widget.items[2],
                              selected: widget.selectedIndex == 2,
                              onTap: () => widget.onSelect(2),
                            ),
                          ),
                          Expanded(
                            child: _NavbarIconSlot(
                              key: Key(widget.items[3].keyName),
                              item: widget.items[3],
                              selected: widget.selectedIndex == 3,
                              onTap: () => widget.onSelect(3),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 4. Elevated Floating Center Volt-Lime `+` FAB
                    Positioned(
                      top: 2,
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
                                    color: Color(0x66C2FF0A),
                                    blurRadius: 20,
                                    offset: Offset(0, 6),
                                  ),
                                  BoxShadow(
                                    color: Color(0xB8000000),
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
                    ),
                  ],
                );
              },
            );
          },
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
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            transform: Matrix4.translationValues(0, selected ? 2.0 : 0.0, 0),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 280),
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

/// Paints the sculpted Tactile Carbon 3D floating pill dock with:
/// - Deep smooth center U-notch cradling the floating `+` FAB
/// - Subtle concave top-edge dimple under the active glowing orb
class _CurvedDockPainter extends CustomPainter {
  const _CurvedDockPainter({
    required this.activeDimpleX,
    required this.dimpleDepth,
  });

  final double activeDimpleX;
  final double dimpleDepth;

  Path _buildDockPath(Size size) {
    final w = size.width;
    final h = size.height;
    final r = h / 2.0;
    final cx = w / 2.0;

    // Center FAB cradle dimensions
    const notchHalfW = 46.0;
    const notchDepth = 27.0;

    // Subtle dimple around active tab icon
    const dimpleHalfW = 22.0;
    final hasLeftDimple =
        dimpleDepth > 0.2 && activeDimpleX < cx - notchHalfW - dimpleHalfW;
    final hasRightDimple =
        dimpleDepth > 0.2 && activeDimpleX > cx + notchHalfW + dimpleHalfW;

    final path = Path()..moveTo(r, 0);

    // Top-left segment (with optional subtle dimple)
    if (hasLeftDimple) {
      final dx = activeDimpleX.clamp(r + dimpleHalfW + 4, cx - notchHalfW - dimpleHalfW - 2);
      path.lineTo(dx - dimpleHalfW, 0);
      path.cubicTo(
        dx - dimpleHalfW * 0.45,
        0,
        dx - dimpleHalfW * 0.38,
        dimpleDepth,
        dx,
        dimpleDepth,
      );
      path.cubicTo(
        dx + dimpleHalfW * 0.38,
        dimpleDepth,
        dx + dimpleHalfW * 0.45,
        0,
        dx + dimpleHalfW,
        0,
      );
    }

    // Center smooth concave U-cradle for `+` FAB
    path.lineTo(cx - notchHalfW, 0);
    path.cubicTo(
      cx - notchHalfW * 0.56,
      0,
      cx - notchHalfW * 0.54,
      notchDepth,
      cx,
      notchDepth,
    );
    path.cubicTo(
      cx + notchHalfW * 0.54,
      notchDepth,
      cx + notchHalfW * 0.56,
      0,
      cx + notchHalfW,
      0,
    );

    // Top-right segment (with optional subtle dimple)
    if (hasRightDimple) {
      final dx = activeDimpleX.clamp(cx + notchHalfW + dimpleHalfW + 2, w - r - dimpleHalfW - 4);
      path.lineTo(dx - dimpleHalfW, 0);
      path.cubicTo(
        dx - dimpleHalfW * 0.45,
        0,
        dx - dimpleHalfW * 0.38,
        dimpleDepth,
        dx,
        dimpleDepth,
      );
      path.cubicTo(
        dx + dimpleHalfW * 0.38,
        dimpleDepth,
        dx + dimpleHalfW * 0.45,
        0,
        dx + dimpleHalfW,
        0,
      );
    }

    // Right semicircular endcap
    path.lineTo(w - r, 0);
    path.arcToPoint(
      Offset(w - r, h),
      radius: Radius.circular(r),
      clockwise: true,
    );

    // Bottom edge & left semicircular endcap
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
    final path = _buildDockPath(size);

    // Deep soft floating drop shadow
    canvas.drawShadow(path, const Color(0xE6000000), 18, true);

    // Sculpted Tactile Carbon 3D surface fill
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1D2318), Color(0xFF0E120B)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fillPaint);

    // Crisp rim highlight (subtle lime-tinted top edge)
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
  bool shouldRepaint(covariant _CurvedDockPainter oldDelegate) =>
      oldDelegate.activeDimpleX != activeDimpleX ||
      oldDelegate.dimpleDepth != dimpleDepth;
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
          OrixoColors.voltLime.withValues(alpha: 0.52),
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
      3.8,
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
