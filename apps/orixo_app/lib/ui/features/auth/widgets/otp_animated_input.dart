import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/orixo_theme.dart';
import '../../../core/widgets/orixo_motion.dart';

enum OtpVisualPhase { entering, verifying, success, error }

/// 5-Digit Tactile OTP Input + Video-Reference Verification Choreography:
/// - Entering: 5 dark carbon rounded-square tiles inside a top-right notched border box
///   (`کد تایید ۵ رقمی`) with blinking Volt-Lime cursor and crisp digit pop-in.
/// - Verifying: All 5 tiles detach from the row, orbit smoothly in a 5-point ring around
///   the center with slight dynamic tilt, then converge into a single central tile.
/// - Success: Volt-Lime pulse ripple expands outward while a crisp checkmark draws in
///   and "تأیید شد • ورود ایمن" fades into place.
/// - Error: Tiles snap back to row with a damped horizontal shake.
class OrixoAnimatedOtpBox extends StatefulWidget {
  const OrixoAnimatedOtpBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.fieldKey,
    required this.phase,
    required this.onChanged,
    required this.onSubmitted,
    this.length = 5,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final GlobalKey fieldKey;
  final OtpVisualPhase phase;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final int length;

  @override
  State<OrixoAnimatedOtpBox> createState() => _OrixoAnimatedOtpBoxState();
}

class _OrixoAnimatedOtpBoxState extends State<OrixoAnimatedOtpBox>
    with TickerProviderStateMixin {
  late final AnimationController _orbitCtrl;
  late final AnimationController _successCtrl;
  late final AnimationController _shakeCtrl;

  Timer? _cursorTimer;
  bool _cursorVisible = true;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _focused = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
    _syncCursorTimer();
    _syncPhaseAnimations(null, widget.phase);
  }

  @override
  void didUpdateWidget(covariant OrixoAnimatedOtpBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase) {
      _syncPhaseAnimations(oldWidget.phase, widget.phase);
      _syncCursorTimer();
    }
  }

  void _onFocusChanged() {
    if (!mounted) return;
    final hasFocus = widget.focusNode.hasFocus;
    if (_focused != hasFocus) {
      setState(() => _focused = hasFocus);
      _syncCursorTimer();
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  void _syncCursorTimer() {
    _cursorTimer?.cancel();
    _cursorTimer = null;
    if (_focused && widget.phase == OtpVisualPhase.entering) {
      _cursorVisible = true;
      _cursorTimer = Timer.periodic(const Duration(milliseconds: 520), (_) {
        if (!mounted) return;
        setState(() => _cursorVisible = !_cursorVisible);
      });
    } else {
      _cursorVisible = false;
    }
  }

  void _syncPhaseAnimations(OtpVisualPhase? oldPhase, OtpVisualPhase newPhase) {
    switch (newPhase) {
      case OtpVisualPhase.entering:
        _orbitCtrl.reset();
        _successCtrl.reset();
        break;
      case OtpVisualPhase.verifying:
        _successCtrl.reset();
        _orbitCtrl.forward(from: 0.0);
        break;
      case OtpVisualPhase.success:
        _orbitCtrl.value = 1.0;
        _successCtrl.forward(from: 0.0);
        break;
      case OtpVisualPhase.error:
        _orbitCtrl.reset();
        _successCtrl.reset();
        _shakeCtrl.forward(from: 0.0);
        break;
    }
  }

  @override
  void dispose() {
    _cursorTimer?.cancel();
    widget.focusNode.removeListener(_onFocusChanged);
    widget.controller.removeListener(_onTextChanged);
    _orbitCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  List<String> _digits() {
    final raw = widget.controller.text;
    return List.generate(widget.length, (i) => i < raw.length ? raw[i] : '');
  }

  @override
  Widget build(BuildContext context) {
    final isAnimatingVerify = widget.phase == OtpVisualPhase.verifying ||
        widget.phase == OtpVisualPhase.success;

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Persistent TextField (keeps iOS keyboard rock-solid without flicker)
          Positioned.fill(
            child: Opacity(
              opacity: 0.0,
              child: KeyedSubtree(
                key: widget.fieldKey,
                child: TextField(
                  key: const Key('otp_input_field'),
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  enabled: !isAnimatingVerify,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  textDirection: TextDirection.ltr,
                  maxLength: widget.length,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  enableInteractiveSelection: false,
                  onChanged: widget.onChanged,
                  onEditingComplete: widget.onSubmitted,
                  onSubmitted: (_) => widget.onSubmitted(),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                  ),
                ),
              ),
            ),
          ),

          if (!isAnimatingVerify)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (!widget.focusNode.hasFocus) {
                  widget.focusNode.requestFocus();
                }
              },
              child: AnimatedBuilder(
                animation: _shakeCtrl,
                builder: (context, child) {
                  final t = _shakeCtrl.value;
                  final dx = t > 0 && t < 1
                      ? math.sin(t * math.pi * 6) * (1.0 - t) * 10.0
                      : 0.0;
                  return Transform.translate(offset: Offset(dx, 0), child: child);
                },
                child: OrixoNotchedBorderBox(
                  label: 'کد تایید ۵ رقمی',
                  focused: _focused,
                  error: widget.phase == OtpVisualPhase.error,
                  backgroundColor: const Color(0xFF080A07),
                  labelBackgroundColor: const Color(0xFF0D100B),
                  padding: const EdgeInsets.fromLTRB(10, 20, 10, 16),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final digits = _digits();
                        final activeIndex = widget.controller.text.length
                            .clamp(0, widget.length - 1);
                        const tileGap = 7.0;
                        final rawTileW = ((constraints.maxWidth -
                                    tileGap * (widget.length - 1) -
                                    2.0) /
                                widget.length)
                            .floorToDouble();
                        final tileW = rawTileW.clamp(30.0, 54.0);
                        final tileH = (tileW * 1.12).clamp(44.0, 58.0);

                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(widget.length, (i) {
                              final ch = digits[i];
                              final isCurrent = _focused &&
                                  (i == activeIndex) &&
                                  (widget.controller.text.length <
                                          widget.length ||
                                      i == widget.length - 1);
                              final isFilled = ch.isNotEmpty;

                              return Padding(
                                padding: EdgeInsets.only(
                                  right: i < widget.length - 1 ? tileGap : 0,
                                ),
                                child: _OtpDigitTile(
                                  width: tileW,
                                  height: tileH,
                                  digit: ch,
                                  isActive: isCurrent,
                                  isFilled: isFilled,
                                  isError: widget.phase == OtpVisualPhase.error,
                                  showCursor:
                                      isCurrent && !isFilled && _cursorVisible,
                                ),
                              );
                            }),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            )
          else
            _OtpVerifyChoreographyStage(
              digits: _digits(),
              orbitAnim: _orbitCtrl,
              successAnim: _successCtrl,
              isSuccess: widget.phase == OtpVisualPhase.success,
            ),
        ],
      ),
    );
  }
}

class _OtpDigitTile extends StatelessWidget {
  const _OtpDigitTile({
    required this.width,
    required this.height,
    required this.digit,
    required this.isActive,
    required this.isFilled,
    required this.isError,
    required this.showCursor,
  });

  final double width;
  final double height;
  final String digit;
  final bool isActive;
  final bool isFilled;
  final bool isError;
  final bool showCursor;

  @override
  Widget build(BuildContext context) {
    final borderColor = isError
        ? const Color(0xFFFF6B6B)
        : isActive
            ? OrixoColors.voltLime
            : isFilled
                ? const Color(0x70C2FF0A)
                : const Color(0x22FFFFFF);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isActive
              ? const [Color(0xFF21291A), Color(0xFF10150C)]
              : const [Color(0xFF171C13), Color(0xFF0C0F0A)],
        ),
        border: Border.all(
          color: borderColor,
          width: isActive ? 1.7 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive ? const Color(0x38C2FF0A) : const Color(0x7A000000),
            offset: const Offset(0, 5),
            blurRadius: isActive ? 14 : 8,
          ),
        ],
      ),
      child: Center(
        child: isFilled
            ? TweenAnimationBuilder<double>(
                key: ValueKey('digit_$digit'),
                tween: Tween(begin: 0.65, end: 1.0),
                duration: const Duration(milliseconds: 190),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: child,
                ),
                child: Text(
                  digit,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: OrixoColors.textPrimary,
                  ),
                ),
              )
            : AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: showCursor ? 1.0 : 0.0,
                child: Container(
                  width: 2.2,
                  height: 22,
                  decoration: BoxDecoration(
                    color: OrixoColors.voltLime,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Video 1 Choreography Stage:
/// 1) 5 tactile tiles expand into a rotating 5-point orbit around center
/// 2) All 5 tiles converge inward into 1 glowing central tile
/// 3) Volt-Lime pulse ripple + animated checkmark + "تأیید شد • ورود ایمن"
class _OtpVerifyChoreographyStage extends StatelessWidget {
  const _OtpVerifyChoreographyStage({
    required this.digits,
    required this.orbitAnim,
    required this.successAnim,
    required this.isSuccess,
  });

  final List<String> digits;
  final Animation<double> orbitAnim;
  final Animation<double> successAnim;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 196,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: Listenable.merge([orbitAnim, successAnim]),
        builder: (context, _) {
          final t = orbitAnim.value;
          final s = successAnim.value;

          // Stage split:
          // [0.00 -> 0.22]: Detach from horizontal row into 5-point ring
          // [0.22 -> 0.76]: Smooth orbital spin with subtle tilt
          // [0.76 -> 1.00]: Converge all 5 tiles into center
          final detach = Curves.easeOutCubic
              .transform((t / 0.22).clamp(0.0, 1.0));
          final spinProgress =
              Curves.easeInOutCubic.transform(((t - 0.14) / 0.68).clamp(0.0, 1.0));
          final converge = Curves.easeInCubic
              .transform(((t - 0.74) / 0.26).clamp(0.0, 1.0));

          final ringRadius = 50.0 * detach * (1.0 - converge);
          final spinAngle = spinProgress * math.pi * 1.45;
          final tileTilt = math.sin(spinProgress * math.pi * 2) *
              0.20 *
              (1.0 - converge);

          final count = digits.length;
          const tileSize = 48.0;

          return Stack(
            alignment: Alignment.center,
            children: [
              // Subtle ambient Volt-Lime halo behind orbit / success
              Container(
                width: isSuccess ? 148 : 124,
                height: isSuccess ? 148 : 124,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      OrixoColors.voltLime
                          .withValues(alpha: isSuccess ? 0.26 : 0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),

              // Expanding Volt-Lime Radar Ripple on Success
              if (isSuccess)
                CustomPaint(
                  size: const Size(184, 184),
                  painter: _SuccessRipplePainter(progress: s),
                ),

              // Orbiting / Converging 5 Tiles
              if (!isSuccess)
                ...List.generate(count, (i) {
                  final startX = (i - (count - 1) / 2.0) * 54.0;
                  final angle =
                      -math.pi / 2 + (i * 2 * math.pi / count) + spinAngle;
                  final orbitX = math.cos(angle) * ringRadius;
                  final orbitY = math.sin(angle) * ringRadius;

                  final dx = startX * (1.0 - detach) + orbitX;
                  final dy = orbitY;
                  final tileScale = 1.0 - (0.08 * converge);

                  return Transform.translate(
                    offset: Offset(dx, dy),
                    child: Transform.rotate(
                      angle: tileTilt * (i.isEven ? 1 : -1),
                      child: Transform.scale(
                        scale: tileScale,
                        child: Container(
                          width: tileSize,
                          height: tileSize,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF1F2618), Color(0xFF0C1009)],
                            ),
                            border: Border.all(
                              color: Color.lerp(
                                const Color(0x70C2FF0A),
                                OrixoColors.voltLime,
                                converge,
                              )!,
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x99000000),
                                offset: Offset(0, 6),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Opacity(
                              opacity: (1.0 - converge * 1.4).clamp(0.0, 1.0),
                              child: Text(
                                digits[i],
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: OrixoColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                })
              else
                // Final Merged Central Tile with Animated Checkmark
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: Curves.easeOutBack.transform(s.clamp(0.0, 1.0)),
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF1E2616), Color(0xFF0C1009)],
                          ),
                          border: Border.all(
                            color: OrixoColors.voltLime,
                            width: 2.0,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x4CC2FF0A),
                              blurRadius: 20,
                              spreadRadius: 1,
                            ),
                            BoxShadow(
                              color: Color(0xB3000000),
                              offset: Offset(0, 8),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          painter: _AnimatedCheckPainter(
                            progress: Curves.easeOutCubic
                                .transform(((s - 0.12) / 0.65).clamp(0.0, 1.0)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Opacity(
                      opacity: Curves.easeOut
                          .transform(((s - 0.25) / 0.55).clamp(0.0, 1.0)),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OrixoIcon(
                            Icons.verified_user_rounded,
                            size: 16,
                            color: OrixoColors.voltLime,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'تأیید شد • ورود ایمن',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: OrixoColors.voltLime,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SuccessRipplePainter extends CustomPainter {
  const _SuccessRipplePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 14);
    final p1 = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final r1 = 30.0 + p1 * 58.0;
    final op1 = (1.0 - p1).clamp(0.0, 1.0) * 0.72;

    canvas.drawCircle(
      center,
      r1,
      Paint()
        ..color = OrixoColors.voltLime.withValues(alpha: op1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final p2 = Curves.easeOutCubic
        .transform(((progress - 0.18) / 0.82).clamp(0.0, 1.0));
    if (p2 > 0) {
      final r2 = 28.0 + p2 * 44.0;
      final op2 = (1.0 - p2).clamp(0.0, 1.0) * 0.40;
      canvas.drawCircle(
        center,
        r2,
        Paint()
          ..color = OrixoColors.voltLime.withValues(alpha: op2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SuccessRipplePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _AnimatedCheckPainter extends CustomPainter {
  const _AnimatedCheckPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    final p1 = Offset(size.width * 0.28, size.height * 0.52);
    final p2 = Offset(size.width * 0.44, size.height * 0.67);
    final p3 = Offset(size.width * 0.73, size.height * 0.35);

    final paint = Paint()
      ..color = OrixoColors.voltLime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress < 0.4) {
      final seg = progress / 0.4;
      path.lineTo(
        p1.dx + (p2.dx - p1.dx) * seg,
        p1.dy + (p2.dy - p1.dy) * seg,
      );
    } else {
      path.lineTo(p2.dx, p2.dy);
      final seg = ((progress - 0.4) / 0.6).clamp(0.0, 1.0);
      path.lineTo(
        p2.dx + (p3.dx - p2.dx) * seg,
        p2.dy + (p3.dy - p2.dy) * seg,
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
