import 'package:material_ui/material_ui.dart';

/// ORIXO-FIT Locked Design Tokens — Theme 4: Tactile Carbon 3D + Volt Lime + Calorie Rays
abstract final class OrixoColors {
  static const Color bgObsidian = Color(0xFF070906);
  static const Color bgDeepest = Color(0xFF050605);
  static const Color carbonTop = Color(0xFF131710);
  static const Color carbonBottom = Color(0xFF080A07);
  static const Color pillTop = Color(0xFF151912);
  static const Color pillBottom = Color(0xFF090C07);

  static const Color voltLime = Color(0xFFC2FF0A);
  static const Color voltLimeLight = Color(0xFFCCFF1A);
  static const Color voltLimeDeep = Color(0xFF99DB00);
  static const Color oliveGlow = Color(0xFF4A720C);
  static const Color cobaltAccent = Color(0xFF3B82F6);

  static const Color textPrimary = Color(0xFFF6FAF0);
  static const Color textSecondary = Color(0xFFD5E2C8);
  static const Color textMuted = Color(0xFF94A38A);
  static const Color textOnVolt = Color(0xFF080B05);

  static const Color borderSubtle = Color(0x16FFFFFF);
  static const Color borderLimeSoft = Color(0x38C2FF0A);
}

ThemeData buildOrixoTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'ModamPro',
    scaffoldBackgroundColor: OrixoColors.bgObsidian,
    colorScheme: const ColorScheme.dark(
      primary: OrixoColors.voltLime,
      onPrimary: OrixoColors.textOnVolt,
      secondary: OrixoColors.voltLimeDeep,
      onSecondary: OrixoColors.textOnVolt,
      surface: OrixoColors.carbonTop,
      onSurface: OrixoColors.textPrimary,
      outline: OrixoColors.borderSubtle,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: OrixoColors.carbonBottom,
      hintStyle: const TextStyle(color: OrixoColors.textMuted, fontSize: 13),
      labelStyle: const TextStyle(color: OrixoColors.textSecondary, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: OrixoColors.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: OrixoColors.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: OrixoColors.voltLime, width: 1.5),
      ),
    ),
  );
}

/// STRICT ORIXO RTL RULE: Non-directional icons NEVER mirror in Persian RTL mode.
/// Pass [bold: true] to visually thicken icon strokes to match ModamPro Bold/ExtraBold text.
class OrixoIcon extends StatelessWidget {
  const OrixoIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.bold = false,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? OrixoColors.textPrimary;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(
        icon,
        size: size,
        color: effectiveColor,
        shadows: bold
            ? [
                Shadow(color: effectiveColor, offset: const Offset(0.45, 0)),
                Shadow(color: effectiveColor, offset: const Offset(-0.45, 0)),
                Shadow(color: effectiveColor, offset: const Offset(0, 0.45)),
                Shadow(color: effectiveColor, offset: const Offset(0, -0.45)),
              ]
            : null,
      ),
    );
  }
}

/// Chunky, high-craft directional navigation arrow matching ModamPro ExtraBold weight.
/// Automatically points along reading flow:
/// - Persian RTL: forward (`ادامه` / `بعدی`) points LEFT (`←`), back (`قبلی`) points RIGHT (`→`).
/// - English LTR: forward (`Continue` / `Next`) points RIGHT (`→`), back (`Back`) points LEFT (`←`).
class OrixoArrowIcon extends StatelessWidget {
  const OrixoArrowIcon({
    super.key,
    required this.isForward,
    this.size = 20,
    this.strokeWidth = 2.85,
    this.color = OrixoColors.textOnVolt,
  });

  final bool isForward;
  final double size;
  final double strokeWidth;
  final Color color;

  bool pointsLeftFor(TextDirection direction) {
    final isRtl = direction == TextDirection.rtl;
    return isForward ? isRtl : !isRtl;
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final pointsLeft = pointsLeftFor(direction);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BoldArrowPainter(
          pointsLeft: pointsLeft,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _BoldArrowPainter extends CustomPainter {
  const _BoldArrowPainter({
    required this.pointsLeft,
    required this.color,
    required this.strokeWidth,
  });

  final bool pointsLeft;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final cy = h * 0.5;
    final padX = w * 0.16;
    final headLen = w * 0.30;

    if (pointsLeft) {
      // Shaft
      canvas.drawLine(Offset(w - padX, cy), Offset(padX + 1, cy), paint);
      // Arrowhead pointing left
      final head = Path()
        ..moveTo(padX + headLen, cy - headLen)
        ..lineTo(padX, cy)
        ..lineTo(padX + headLen, cy + headLen);
      canvas.drawPath(head, paint);
    } else {
      // Shaft
      canvas.drawLine(Offset(padX, cy), Offset(w - padX - 1, cy), paint);
      // Arrowhead pointing right
      final head = Path()
        ..moveTo(w - padX - headLen, cy - headLen)
        ..lineTo(w - padX, cy)
        ..lineTo(w - padX - headLen, cy + headLen);
      canvas.drawPath(head, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoldArrowPainter oldDelegate) =>
      oldDelegate.pointsLeft != pointsLeft ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Smooth tactile transition wrapper whenever the app locale switches between FA (RTL) and EN (LTR).
/// Uses a single AnimationController (never duplicates GoRouter's Navigator GlobalKey).
class OrixoLocaleTransition extends StatefulWidget {
  const OrixoLocaleTransition({
    super.key,
    required this.localeCode,
    required this.child,
  });

  final String localeCode;
  final Widget child;

  @override
  State<OrixoLocaleTransition> createState() => _OrixoLocaleTransitionState();
}

class _OrixoLocaleTransitionState extends State<OrixoLocaleTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  double _slideSign = 1.0;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: 1.0,
    );
    final curved = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    _opacity = Tween<double>(begin: 0.18, end: 1.0).animate(curved);
    _scale = Tween<double>(begin: 0.972, end: 1.0).animate(curved);
  }

  @override
  void didUpdateWidget(covariant OrixoLocaleTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.localeCode != widget.localeCode) {
      _slideSign = widget.localeCode == 'fa' ? 1.0 : -1.0;
      _anim.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_anim.value);
        final dx = (1.0 - t) * 14.0 * _slideSign;
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.scale(
              scale: _scale.value,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Signature Calorie-Screen Smoked Diagonal Olive-Lime Caustic Light-Rays Background.
/// Uses a smooth full-viewport vertical fade mask so caustic rays NEVER hard-cut halfway down.
class CalorieRaysBackground extends StatelessWidget {
  const CalorieRaysBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: OrixoColors.bgObsidian,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.34, 0.72, 1.0],
            colors: [
              Color(0xFF283D09),
              Color(0xFF131D09),
              Color(0xFF080A06),
              Color(0xFF050605),
            ],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _CalorieRaysPainter()),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _CalorieRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;

    final glowLeft = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.55, -0.82),
        radius: 1.05,
        colors: [
          Color(0x52A6E814),
          Color(0x204A720C),
          Color(0x00000000),
        ],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, glowLeft);

    final glowRight = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.68, -0.88),
        radius: 0.95,
        colors: [
          Color(0x44B8FF16),
          Color(0x1A3B5D0A),
          Color(0x00000000),
        ],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, glowRight);

    // Full-canvas diagonal caustic shafts softly masked to 0% alpha toward bottom
    // (eliminates any horizontal cut-off edge on every screen height/aspect ratio).
    canvas.saveLayer(fullRect, Paint());
    final shaftPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.9, -1.0),
        end: Alignment(0.9, 0.55),
        stops: [0.0, 0.18, 0.34, 0.50, 0.66, 0.82, 1.0],
        colors: [
          Color(0x00000000),
          Color(0x249CE014),
          Color(0x00000000),
          Color(0x2084C612),
          Color(0x00000000),
          Color(0x22B0F516),
          Color(0x00000000),
        ],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, shaftPaint);

    final verticalFadeMask = Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.25, 0.62, 0.88, 1.0],
        colors: [
          Color(0xFFFFFFFF),
          Color(0xE0FFFFFF),
          Color(0x45FFFFFF),
          Color(0x00FFFFFF),
          Color(0x00FFFFFF),
        ],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, verticalFadeMask);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-bleed Volt-Lime Onboarding Backdrop (Left Reference Screen).
class OnboardingVoltBackground extends StatelessWidget {
  const OnboardingVoltBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF060805),
        gradient: RadialGradient(
          center: Alignment(0.0, -0.62),
          radius: 1.15,
          stops: [0.0, 0.38, 0.72, 1.0],
          colors: [
            Color(0xFF9BE800),
            Color(0xFF629F00),
            Color(0xFF1F3404),
            Color(0xFF060805),
          ],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );
  }
}

/// Sculpted Tactile Carbon 3D Card (Theme 4 signature surface).
class TactileCarbonCard extends StatelessWidget {
  const TactileCarbonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.highlightBorder = false,
    this.showBorder = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool highlightBorder;
  final bool showBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [OrixoColors.carbonTop, OrixoColors.carbonBottom],
        ),
        border: !showBorder
            ? null
            : highlightBorder
                ? Border.all(color: OrixoColors.voltLime, width: 1.5)
                : Border.all(color: const Color(0x14FFFFFF), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0xD9000000),
            offset: Offset(6, 9),
            blurRadius: 20,
          ),
          BoxShadow(
            color: Color(0x16C2FF0A),
            offset: Offset(-2, -2),
            blurRadius: 9,
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );

    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

/// Sculpted Raised Volt-Lime Primary Button (Theme 4 CTA).
class TactileVoltButton extends StatelessWidget {
  const TactileVoltButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.height = 54,
    this.borderRadius = 22,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final radius = BorderRadius.circular(borderRadius);
    return Opacity(
      opacity: disabled ? 0.5 : 1.0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [OrixoColors.voltLimeLight, OrixoColors.voltLimeDeep],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              offset: Offset(4, 7),
              blurRadius: 16,
            ),
            BoxShadow(
              color: Color(0x38C2FF0A),
              offset: Offset(0, 0),
              blurRadius: 14,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onPressed,
            borderRadius: radius,
            splashColor: const Color(0x26080B05),
            highlightColor: const Color(0x14080B05),
            child: Container(
              height: height,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DefaultTextStyle.merge(
                style: const TextStyle(
                  color: OrixoColors.textOnVolt,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sculpted Dark Carbon Tactile Pill Button.
class TactilePillButton extends StatelessWidget {
  const TactilePillButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.width,
    this.height = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.selected = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final double? width;
  final double height;
  final EdgeInsetsGeometry padding;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [OrixoColors.pillTop, OrixoColors.pillBottom],
        ),
        border: Border.all(
          color: selected ? OrixoColors.voltLime : OrixoColors.borderSubtle,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xD4000000),
            offset: Offset(4, 6),
            blurRadius: 14,
          ),
          BoxShadow(
            color: Color(0x18C2FF0A),
            offset: Offset(-2, -2),
            blurRadius: 7,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          splashColor: const Color(0x22C2FF0A),
          highlightColor: const Color(0x14C2FF0A),
          child: SizedBox(
            width: width,
            height: height,
            child: Padding(
              padding: padding,
              child: Center(
                widthFactor: width == null ? 1.0 : null,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sculpted Circular Tactile Carbon Back Button (perfect 46x46 circle on RTL right).
class OrixoCircleBackButton extends StatelessWidget {
  const OrixoCircleBackButton({
    super.key,
    required this.onPressed,
    this.size = 46,
  });

  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [OrixoColors.pillTop, OrixoColors.pillBottom],
          ),
          border: Border.all(
            color: OrixoColors.borderSubtle,
            width: 1.1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0xB8000000),
              offset: Offset(4, 5),
              blurRadius: 12,
            ),
            BoxShadow(
              color: Color(0x18C2FF0A),
              offset: Offset(-2, -2),
              blurRadius: 7,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            splashColor: const Color(0x24C2FF0A),
            highlightColor: const Color(0x16C2FF0A),
            child: const Center(
              child: OrixoArrowIcon(
                isForward: false,
                color: OrixoColors.textPrimary,
                size: 20,
                strokeWidth: 2.8,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
