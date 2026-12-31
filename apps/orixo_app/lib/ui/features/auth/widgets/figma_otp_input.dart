import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/figma_onboarding_tokens.dart';

enum FigmaOtpPhase {
  entering,
  checking,
  success,
  error,
}

/// Exact 5-digit OTP input matching Figma `Auth / Five digit code` (`18:930`):
/// - `State=0..5`: 5 tiles (`56×56`, `r=16`, `gap=12`), fill `#101319`, border `#64748B`
///   (active slot highlights `#8AB4FF` when focused).
/// - `State=Error`: border `#F36B7F`.
/// - `State=Checking0..Checking7`: tiles turn `#101C32` / `#3F78DF`, shrink to `44×44` (`r=14`),
///   orbit clockwise through the exact 5-point pentagon vertices, then converge into a single
///   centered `56×56` circle (`r=28`) as tiles 1..4 fade out.
/// - `State=Checking8`: center circle turns `#15803D` / `#4ADE80` with crisp white `✓`.
class FigmaOtpInput extends StatefulWidget {
  const FigmaOtpInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.phase,
    required this.onChanged,
    required this.onSubmitted,
    this.textFieldKey,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final FigmaOtpPhase phase;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final Key? textFieldKey;

  @override
  State<FigmaOtpInput> createState() => _FigmaOtpInputState();
}

class _FigmaOtpInputState extends State<FigmaOtpInput>
    with TickerProviderStateMixin {
  late final AnimationController _checkCtrl;
  late final AnimationController _shakeCtrl;

  @override
  void initState() {
    super.initState();
    // Exact choreography timing:
    // 0.00–0.18: gather into 5-point pentagon (44×44, r=14)
    // 0.18–0.78: orbit 1 full revolution clockwise around pentagon
    // 0.78–1.00: converge to center circle (56×56, r=28) & fade tiles 1..4
    _checkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1180),
    );
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    widget.controller.addListener(_onTextChanged);
    widget.focusNode.addListener(_onTextChanged);
    _syncPhase(widget.phase, initial: true);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant FigmaOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase) {
      _syncPhase(widget.phase, initial: false);
    }
  }

  void _syncPhase(FigmaOtpPhase phase, {required bool initial}) {
    if (phase == FigmaOtpPhase.checking) {
      _checkCtrl.forward(from: 0.0);
    } else if (phase == FigmaOtpPhase.success) {
      _checkCtrl.value = 1.0;
    } else if (phase == FigmaOtpPhase.error) {
      _checkCtrl.reset();
      if (!initial) _shakeCtrl.forward(from: 0.0);
    } else {
      _checkCtrl.reset();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    widget.focusNode.removeListener(_onTextChanged);
    _checkCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    final hasFocus = widget.focusNode.hasFocus;
    final isChecking = widget.phase == FigmaOtpPhase.checking;
    final isSuccess = widget.phase == FigmaOtpPhase.success;
    final isError = widget.phase == FigmaOtpPhase.error;
    final isAnimating = isChecking || isSuccess;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!isAnimating) {
          widget.focusNode.requestFocus();
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.maxWidth;
          // Figma reference: 5 × 56px + 4 × 12px = 328px inside 342px content width
          const gap = 12.0;
          final tileSize =
              math.min(56.0, ((maxW - gap * 4) / 5.0).floorToDouble())
                  .clamp(44.0, 56.0);
          final totalRowW = tileSize * 5 + gap * 4;
          final startX = (maxW - totalRowW) / 2.0;
          final centerX = maxW / 2.0;
          // Allow vertical room for the pentagon orbit without shifting sibling layout
          final stageH = isAnimating ? 136.0 : tileSize;
          final centerY = stageH / 2.0;
          final orbitRadius = math.min(48.0, (stageH - 44.0) / 2.0);

          return AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            height: stageH,
            width: maxW,
            child: AnimatedBuilder(
              animation: Listenable.merge([_checkCtrl, _shakeCtrl]),
              builder: (context, _) {
                final t = _checkCtrl.value;
                final shakeDx = isError
                    ? math.sin(_shakeCtrl.value * math.pi * 4) *
                        (1 - _shakeCtrl.value) *
                        8.0
                    : 0.0;

                return Transform.translate(
                  offset: Offset(shakeDx, 0),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // Real native keyboard input (accessible, zero visual interference)
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.0,
                          child: TextField(
                            key: widget.textFieldKey,
                            controller: widget.controller,
                            focusNode: widget.focusNode,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            maxLength: 5,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(5),
                            ],
                            decoration: const InputDecoration(
                              counterText: '',
                              border: InputBorder.none,
                            ),
                            onChanged: widget.onChanged,
                            onSubmitted: (_) => widget.onSubmitted(),
                          ),
                        ),
                      ),

                      // 5 animated OTP digit tiles (exact LTR digit order 0..4)
                      ...List.generate(5, (i) {
                        final rowLeft = startX + i * (tileSize + gap);
                        final rowCenterX = rowLeft + tileSize / 2.0;

                        double cx = rowCenterX;
                        double cy = centerY;
                        double w = tileSize;
                        double radius = 16.0;
                        double opacity = 1.0;

                        if (isChecking) {
                          if (t < 0.18) {
                            final p = Curves.easeInOut.transform(t / 0.18);
                            final baseAng = -math.pi / 2 + i * (2 * math.pi / 5);
                            final px = centerX + math.cos(baseAng) * orbitRadius;
                            final py = centerY + math.sin(baseAng) * orbitRadius;
                            cx = rowCenterX + (px - rowCenterX) * p;
                            cy = centerY + (py - centerY) * p;
                            w = tileSize + (44.0 - tileSize) * p;
                            radius = 16.0 + (14.0 - 16.0) * p;
                          } else if (t < 0.78) {
                            final p = (t - 0.18) / 0.60;
                            final ang = -math.pi / 2 +
                                i * (2 * math.pi / 5) +
                                p * (2 * math.pi);
                            cx = centerX + math.cos(ang) * orbitRadius;
                            cy = centerY + math.sin(ang) * orbitRadius;
                            w = 44.0;
                            radius = 14.0;
                          } else {
                            final p = Curves.easeInOut
                                .transform(((t - 0.78) / 0.22).clamp(0.0, 1.0));
                            final baseAng = -math.pi / 2 + i * (2 * math.pi / 5);
                            final px = centerX + math.cos(baseAng) * orbitRadius;
                            final py = centerY + math.sin(baseAng) * orbitRadius;
                            cx = px + (centerX - px) * p;
                            cy = py + (centerY - py) * p;
                            w = 44.0 + (tileSize - 44.0) * p;
                            radius = 14.0 + (tileSize / 2.0 - 14.0) * p;
                            if (i > 0) opacity = (1.0 - p).clamp(0.0, 1.0);
                          }
                        } else if (isSuccess) {
                          cx = centerX;
                          cy = centerY;
                          w = tileSize;
                          radius = tileSize / 2.0;
                          opacity = i == 0 ? 1.0 : 0.0;
                        }

                        final hasChar = i < code.length;
                        final isActiveSlot = !isAnimating &&
                            hasFocus &&
                            (i == code.length || (code.length == 5 && i == 4));

                        Color fill = FigmaOrixoColors.inputSurface;
                        Color border = FigmaOrixoColors.inputBorder;
                        if (isSuccess && i == 0) {
                          fill = FigmaOrixoColors.successFill;
                          border = FigmaOrixoColors.successBorder;
                        } else if (isChecking) {
                          fill = FigmaOrixoColors.checkingFill;
                          border = FigmaOrixoColors.checkingBorder;
                        } else if (isError) {
                          border = FigmaOrixoColors.errorBorder;
                        } else if (isActiveSlot) {
                          border = FigmaOrixoColors.inputFocus;
                        }

                        final displayChar = (isSuccess && i == 0)
                            ? '✓'
                            : (isChecking && t >= 0.78)
                                ? ''
                                : (hasChar ? code[i] : '');

                        return Positioned(
                          left: cx - w / 2.0,
                          top: cy - w / 2.0,
                          width: w,
                          height: w,
                          child: Opacity(
                            opacity: opacity,
                            child: Container(
                              decoration: BoxDecoration(
                                color: fill,
                                borderRadius: BorderRadius.circular(radius),
                                border: Border.all(
                                  color: border,
                                  width: 1.0,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  displayChar,
                                  textDirection: TextDirection.ltr,
                                  style: FigmaOrixoType.sf(
                                    size: isSuccess ? 26 : 24,
                                    weight: FontWeight.w600,
                                    color: FigmaOrixoColors.pureWhite,
                                    height: 32 / 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
