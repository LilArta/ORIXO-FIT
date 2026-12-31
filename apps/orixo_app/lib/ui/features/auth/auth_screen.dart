import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/api_client.dart';
import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/figma_onboarding_tokens.dart';
import '../../core/utils/orixo_numerals.dart';
import '../../core/widgets/orixo_motion.dart';
import 'widgets/figma_otp_input.dart';

/// Screens 05 (`18:31` — `05 / ورود با موبایل`) and 06 (`18:61` — `06 / تأیید شماره`).
/// Preserves 100% of existing Auth/OTP/Admin/Ban/Cooldown/Mock-SMS logic while
/// reproducing every Figma layout, typography, open-legend SVG border, 7-stop hero fade,
/// and 5-digit Checking0..Checking8 verification animation.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with WidgetsBindingObserver, OrixoKeyboardDismissMixin {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _phoneFocus = FocusNode();
  final _otpFocus = FocusNode();

  bool _otpSent = false;
  bool _phoneFocused = false;
  bool _loading = false;
  String? _mockSmsCode;
  String? _errorText;
  String _otpDescription = 'کد پنج‌رقمی پیامک‌شده رو وارد کن.';
  FigmaOtpPhase _otpPhase = FigmaOtpPhase.entering;

  final Map<String, DateTime> _cooldownUntilByPhone = {};
  Timer? _cooldownTimer;
  int _cooldownRemaining = 0;

  @override
  void initState() {
    super.initState();
    _phoneFocus.addListener(_onFocusChanged);
    _otpFocus.addListener(_onFocusChanged);
    _phoneCtrl.addListener(_onPhoneChanged);
  }

  void _onFocusChanged() {
    if (!mounted) return;
    final pf = _phoneFocus.hasFocus;
    if (_phoneFocused != pf) {
      setState(() => _phoneFocused = pf);
    }
  }

  void _onPhoneChanged() {
    final raw = _phoneCtrl.text;
    final normalized =
        OrixoNumerals.toLatin(raw).replaceAll(RegExp(r'[^0-9]'), '');
    final clamped =
        normalized.length > 11 ? normalized.substring(0, 11) : normalized;
    if (clamped != raw) {
      _phoneCtrl.value = TextEditingValue(
        text: clamped,
        selection: TextSelection.collapsed(offset: clamped.length),
      );
      return;
    }
    if (mounted) {
      setState(() {
        if (_errorText != null) _errorText = null;
      });
    }
  }

  @override
  void onExternalKeyboardDismissed() {
    if (!mounted) return;
    if (_phoneFocus.hasFocus) _phoneFocus.unfocus();
    if (_otpFocus.hasFocus) _otpFocus.unfocus();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _phoneFocus.removeListener(_onFocusChanged);
    _otpFocus.removeListener(_onFocusChanged);
    _phoneCtrl.removeListener(_onPhoneChanged);
    _phoneFocus.dispose();
    _otpFocus.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  String _normalizedPhoneDigits() {
    return OrixoNumerals.toLatin(_phoneCtrl.text.trim())
        .replaceAll(RegExp(r'[^0-9]'), '');
  }

  void _startCooldownFor(String phone, int seconds) {
    final clamped = seconds.clamp(1, 3600);
    final until = DateTime.now().add(Duration(seconds: clamped));
    _cooldownUntilByPhone[phone] = until;
    _syncCooldownTimer(phone);
  }

  void _syncCooldownTimer(String phone) {
    _cooldownTimer?.cancel();
    final until = _cooldownUntilByPhone[phone];
    if (until == null) {
      if (mounted && _cooldownRemaining != 0) {
        setState(() => _cooldownRemaining = 0);
      }
      return;
    }

    int calcRemaining() {
      final diff = until.difference(DateTime.now()).inSeconds;
      return diff > 0 ? diff : 0;
    }

    final initial = calcRemaining();
    if (mounted) setState(() => _cooldownRemaining = initial);
    if (initial <= 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final rem = calcRemaining();
      setState(() => _cooldownRemaining = rem);
      if (rem <= 0) timer.cancel();
    });
  }

  String _formatCountdown(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _sendOtp({bool isResend = false}) async {
    _phoneFocus.unfocus();
    _otpFocus.unfocus();
    final digits = _normalizedPhoneDigits();
    if (digits.length != 11 || !digits.startsWith('09')) {
      setState(() {
        _errorText = 'لطفاً شماره موبایل ۱۱ رقمی (شروع با 09) وارد کن.';
      });
      return;
    }

    final cfg = widget.controller.adminConfig;

    if (widget.controller.isPhoneBanned(digits)) {
      setState(() {
        _errorText = 'دسترسی این شماره توسط مدیریت سیستم مسدود شده است.';
      });
      return;
    }
    if (!cfg.registrationOpen && !widget.controller.isPhoneRegistered(digits)) {
      setState(() {
        _errorText = 'ثبت‌نام کاربران جدید موقتاً توسط مدیریت بسته شده است.';
      });
      return;
    }

    if (cfg.enforceOtpCooldown) {
      final existingUntil = _cooldownUntilByPhone[digits];
      if (existingUntil != null && existingUntil.isAfter(DateTime.now())) {
        _syncCooldownTimer(digits);
        if (!_otpSent) {
          setState(() {
            _otpSent = true;
            _errorText = null;
            _otpPhase = FigmaOtpPhase.entering;
          });
          return;
        }
        setState(() {
          _errorText =
              'برای دریافت مجدد کد لطفاً ${_formatCountdown(_cooldownRemaining)} صبر کن.';
        });
        return;
      }
    }

    setState(() {
      _loading = true;
      _errorText = null;
    });

    try {
      final res = await widget.controller.api.requestOtp(
        phone: digits,
        language: 'fa',
      );
      if (!mounted) return;
      if (cfg.enforceOtpCooldown) {
        _startCooldownFor(digits, cfg.otpCooldownSeconds);
      }
      setState(() {
        _otpSent = true;
        _mockSmsCode = cfg.mockSmsBannerEnabled ? res.devOtpPreview : null;
        _otpCtrl.clear();
        _otpPhase = FigmaOtpPhase.entering;
        _otpDescription = isResend
            ? 'کد تازه ارسال شد.'
            : 'کد پنج‌رقمی پیامک‌شده رو وارد کن.';
      });
    } on OrixoApiException catch (e) {
      if (!mounted) return;
      if (cfg.enforceOtpCooldown &&
          e.retryAfterSeconds != null &&
          e.retryAfterSeconds! > 0) {
        _startCooldownFor(digits, e.retryAfterSeconds!);
      }
      setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _handleOtpChanged(String value) {
    final clean =
        OrixoNumerals.toLatin(value).replaceAll(RegExp(r'[^0-9]'), '');
    if (clean != value) {
      _otpCtrl.value = TextEditingValue(
        text: clean.length > 5 ? clean.substring(0, 5) : clean,
        selection: TextSelection.collapsed(
          offset: clean.length > 5 ? 5 : clean.length,
        ),
      );
    }
    if (_otpPhase == FigmaOtpPhase.error || _errorText != null) {
      setState(() {
        _otpPhase = FigmaOtpPhase.entering;
        _errorText = null;
      });
    }
    if (clean.length == 5 &&
        !_loading &&
        _otpPhase == FigmaOtpPhase.entering) {
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    if (_loading ||
        _otpPhase == FigmaOtpPhase.checking ||
        _otpPhase == FigmaOtpPhase.success) {
      return;
    }
    final digits = _normalizedPhoneDigits();
    final code = OrixoNumerals.toLatin(_otpCtrl.text.trim())
        .replaceAll(RegExp(r'[^0-9]'), '');
    if (code.length != 5) {
      setState(() {
        _otpPhase = FigmaOtpPhase.error;
        _errorText = 'کد پنج‌رقمی رو کامل وارد کن.';
      });
      return;
    }

    _otpFocus.unfocus();
    setState(() {
      _loading = true;
      _errorText = null;
      _otpPhase = FigmaOtpPhase.checking;
    });

    try {
      final sessionFuture = widget.controller.api.verifyOtp(
        phone: digits,
        code: code,
      );
      // Run exact Figma Checking0..Checking7 pentagon orbit + converge animation
      await Future<void>.delayed(const Duration(milliseconds: 1180));
      final session = await sessionFuture;
      if (!mounted) return;

      // Figma Checking8: emerald success checkmark (`650ms`)
      setState(() {
        _otpPhase = FigmaOtpPhase.success;
      });
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;

      await widget.controller.setSession(session);
      if (!mounted) return;

      if (widget.controller.isCurrentUserSuspended) {
        context.go('/suspended');
      } else if (widget.controller.isOnboardingComplete) {
        context.go('/dashboard');
      } else {
        context.go('/profile-setup');
      }
    } on OrixoApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _otpPhase = FigmaOtpPhase.error;
        _errorText = e.message;
        _otpCtrl.clear();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _editPhone() {
    _otpFocus.unfocus();
    setState(() {
      _otpSent = false;
      _errorText = null;
      _otpCtrl.clear();
      _otpPhase = FigmaOtpPhase.entering;
    });
  }

  @override
  Widget build(BuildContext context) {
    final safe = OrixoSafeMetrics.of(context);
    final kbBottom = MediaQuery.viewInsetsOf(context).bottom;
    final topHeaderOffset = (safe.top + 14.5).clamp(24.0, 82.0);
    final bottomPad = kbBottom > 0
        ? kbBottom + 16.0
        : (safe.bottom + 24.0).clamp(24.0, 56.0);

    final phoneDigits = _normalizedPhoneDigits();
    final isPhoneReady = phoneDigits.length == 11;
    final otpDigits = OrixoNumerals.toLatin(_otpCtrl.text.trim())
        .replaceAll(RegExp(r'[^0-9]'), '');
    final isOtpReady = otpDigits.length == 5;
    final isOtpAnimating = _otpPhase == FigmaOtpPhase.checking ||
        _otpPhase == FigmaOtpPhase.success;

    return Scaffold(
      backgroundColor: FigmaOrixoColors.background,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Full-Bleed Supplied Auth Photo (`18:31` / `18:61`) with 220ms dissolve
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeOut,
                  child: SizedBox.expand(
                    key: ValueKey(_otpSent ? 'otp_photo' : 'phone_photo'),
                    child: Image.asset(
                      _otpSent
                          ? FigmaOrixoAssets.authOtpHero
                          : FigmaOrixoAssets.authPhoneHero,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),

                // 2. Exact 7-Stop Auth Fade to Carbon Black (`#000000`)
                const FigmaHeroFadeOverlay(isAuth: true),

                // 3. Top-Left `orixofit` Brand Symbol + Label (`24, 70.5`)
                FigmaTopBrandHeader(topOffset: topHeaderOffset),

                // 4. Simulated Dev SMS Banner (when enabled in Owner Admin Console)
                if (_otpSent && _mockSmsCode != null)
                  Positioned(
                    left: 24,
                    right: 24,
                    top: topHeaderOffset + 42,
                    child: _DevSmsPreviewBanner(
                      key: const Key('mock_otp_top_banner'),
                      code: _mockSmsCode!,
                    ),
                  ),

                // 5. Bottom Auth Form (lifts smoothly above OS keyboard)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.fromLTRB(24, 0, 24, bottomPad),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeOut,
                        transitionBuilder: (child, anim) =>
                            FadeTransition(opacity: anim, child: child),
                        child: _otpSent
                            ? _buildOtpStage(
                                isOtpReady: isOtpReady,
                                isOtpAnimating: isOtpAnimating,
                              )
                            : _buildPhoneStage(isPhoneReady: isPhoneReady),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Screen 05 (`18:31`) — `05 / ورود با موبایل`
  Widget _buildPhoneStage({required bool isPhoneReady}) {
    final borderColor = _errorText != null
        ? FigmaOrixoColors.errorBorder
        : _phoneFocused
            ? FigmaOrixoColors.inputFocus
            : FigmaOrixoColors.inputBorder;

    return Column(
      key: const ValueKey('auth_stage_phone'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'مسیرت از اینجا شروع می‌شه',
          textAlign: TextAlign.right,
          style: FigmaOrixoType.modam(
            size: 26,
            weight: FontWeight.w700,
            color: FigmaOrixoColors.pureWhite,
            height: 36 / 26,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'شمارهٔ موبایلت رو وارد کن؛\nکد ورود رو برات پیامک می‌کنیم.',
          textAlign: TextAlign.right,
          style: FigmaOrixoType.modam(
            size: 16,
            weight: FontWeight.w400,
            color: FigmaOrixoColors.textSecondary,
            height: 24 / 16,
          ),
        ),
        const SizedBox(height: 28),

        // Open-Legend Phone Field (`342×56`, `r=16`, `#101319`, exact SVG notched border)
        Stack(
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              painter: _OpenLegendBorderPainter(
                borderColor: borderColor,
                fillColor: FigmaOrixoColors.inputSurface,
                radius: 16,
                gapRightStart: 16,
                gapWidth: 102,
              ),
              child: SizedBox(
                height: 56,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      const SizedBox(width: 18),
                      SizedBox(
                        width: 30,
                        child: Text(
                          'IR',
                          style: FigmaOrixoType.sf(
                            size: 16,
                            weight: FontWeight.w600,
                            color: FigmaOrixoColors.countryCode,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 1,
                        height: 28,
                        color: FigmaOrixoColors.inputDivider,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          key: const Key('phone_input_field'),
                          controller: _phoneCtrl,
                          focusNode: _phoneFocus,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          textDirection: TextDirection.ltr,
                          cursorColor: FigmaOrixoColors.primary,
                          cursorWidth: 1.5,
                          maxLength: 11,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(11),
                          ],
                          style: FigmaOrixoType.sf(
                            size: 22,
                            weight: FontWeight.w400,
                            color: FigmaOrixoColors.pureWhite,
                            height: 28 / 22,
                            letterSpacing: 1.6,
                          ),
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                          onSubmitted: (_) {
                            _phoneFocus.unfocus();
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                  ),
                ),
              ),
            ),

            // Top-right open legend text (`228,-10 94x20`, `شماره موبایل`)
            Positioned(
              right: 20,
              top: -10,
              child: IgnorePointer(
                child: Text(
                  'شماره موبایل',
                  style: FigmaOrixoType.modam(
                    size: 14,
                    weight: FontWeight.w400,
                    color: FigmaOrixoColors.textSecondary,
                    height: 20 / 14,
                  ),
                ),
              ),
            ),
          ],
        ),

        if (_errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorText!,
            textAlign: TextAlign.right,
            style: FigmaOrixoType.modam(
              size: 13,
              weight: FontWeight.w400,
              color: FigmaOrixoColors.errorText,
              height: 20 / 13,
            ),
          ),
        ],
        const SizedBox(height: 16),

        // Primary CTA (`342×56`, `r=16`, `#17233B` disabled -> `#2563EB` ready)
        SizedBox(
          height: 56,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isPhoneReady
                  ? FigmaOrixoColors.primary
                  : FigmaOrixoColors.primaryDisabled,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const Key('send_otp_btn'),
                borderRadius: BorderRadius.circular(16),
                onTap: _loading ? null : () => _sendOtp(),
                child: Center(
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: FigmaOrixoColors.pureWhite,
                          ),
                        )
                      : Text(
                          'دریافت کد ورود',
                          style: FigmaOrixoType.modam(
                            size: 16,
                            weight: FontWeight.w700,
                            color: FigmaOrixoColors.pureWhite,
                            height: 24 / 16,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Screen 06 (`18:61`) — `06 / تأیید شماره`
  Widget _buildOtpStage({
    required bool isOtpReady,
    required bool isOtpAnimating,
  }) {
    final cfg = widget.controller.adminConfig;
    final cooldownLocked = cfg.enforceOtpCooldown && _cooldownRemaining > 0;

    return Column(
      key: const ValueKey('auth_stage_otp'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'کد رو وارد کن',
          textAlign: TextAlign.right,
          style: FigmaOrixoType.modam(
            size: 26,
            weight: FontWeight.w700,
            color: FigmaOrixoColors.pureWhite,
            height: 36 / 26,
          ),
        ),
        const SizedBox(height: 8),

        // Description / Error (fades to 0 during Checking0..8 matching Figma)
        AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: isOtpAnimating ? 0.0 : 1.0,
          child: Text(
            _errorText ?? _otpDescription,
            textAlign: TextAlign.right,
            style: FigmaOrixoType.modam(
              size: 16,
              weight: FontWeight.w400,
              color: _errorText != null
                  ? FigmaOrixoColors.errorText
                  : FigmaOrixoColors.textSecondary,
              height: 24 / 16,
            ),
          ),
        ),
        const SizedBox(height: 32),

        // 5-Digit OTP Tiles + Exact Figma Checking0..Checking8 Orbit/Converge/Checkmark
        FigmaOtpInput(
          textFieldKey: const Key('otp_input_field'),
          controller: _otpCtrl,
          focusNode: _otpFocus,
          phase: _otpPhase,
          onChanged: _handleOtpChanged,
          onSubmitted: _verifyOtp,
        ),
        const SizedBox(height: 8),

        // Action Row: Right = `دریافت مجدد کد` (Regular 14), Left = `ویرایش شماره` (Bold 14)
        SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: TextButton(
                  key: const Key('resend_otp_btn'),
                  onPressed: (_loading || isOtpAnimating || cooldownLocked)
                      ? null
                      : () => _sendOtp(isResend: true),
                  style: TextButton.styleFrom(
                    foregroundColor: FigmaOrixoColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(
                    cooldownLocked
                        ? 'ارسال مجدد (${_formatCountdown(_cooldownRemaining)})'
                        : 'دریافت مجدد کد',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FigmaOrixoType.modam(
                      size: 14,
                      weight: FontWeight.w400,
                      color: cooldownLocked
                          ? FigmaOrixoColors.textMuted
                          : FigmaOrixoColors.textSecondary,
                      height: 20 / 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: TextButton(
                  key: const Key('auth_edit_phone_btn'),
                  onPressed: (_loading || isOtpAnimating) ? null : _editPhone,
                  style: TextButton.styleFrom(
                    foregroundColor: FigmaOrixoColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(
                    'ویرایش شماره',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FigmaOrixoType.modam(
                      size: 14,
                      weight: FontWeight.w700,
                      color: FigmaOrixoColors.textSecondary,
                      height: 20 / 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Confirm CTA (`342×56`, `r=16`, `#17233B` disabled -> `#2563EB` active)
        SizedBox(
          height: 56,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: (isOtpReady || isOtpAnimating)
                  ? FigmaOrixoColors.primary
                  : FigmaOrixoColors.primaryDisabled,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const Key('verify_otp_btn'),
                borderRadius: BorderRadius.circular(16),
                onTap: (_loading || isOtpAnimating) ? null : _verifyOtp,
                child: Center(
                  child: Text(
                    'تأیید و ورود',
                    style: FigmaOrixoType.modam(
                      size: 16,
                      weight: FontWeight.w700,
                      color: FigmaOrixoColors.pureWhite,
                      height: 24 / 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Exact painter for Figma's `Border / Open legend` vector
/// (`vector-4932393a323037373b32313a31373132.svg`):
/// Rounded box `r=16` with clean open gap along top-right edge for `شماره موبایل`.
class _OpenLegendBorderPainter extends CustomPainter {
  const _OpenLegendBorderPainter({
    required this.borderColor,
    required this.fillColor,
    required this.radius,
    required this.gapRightStart,
    required this.gapWidth,
  });

  final Color borderColor;
  final Color fillColor;
  final double radius;
  final double gapRightStart;
  final double gapWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = radius;

    // 1. Surface fill `#101319` (`r=16`)
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(r),
    );
    canvas.drawRRect(rrect, Paint()..color = fillColor);

    // 2. Open-legend stroke matching SVG path (`strokeWidth=1`, inset `0.5`)
    const inset = 0.5;
    final right = w - inset;
    final bottom = h - inset;
    const left = inset;
    const top = inset;
    final gapEndX = (w - gapRightStart).clamp(r + 4.0, right - r);
    final gapStartX = (gapEndX - gapWidth).clamp(left + r, gapEndX);

    final path = Path()
      // Start right after top-right legend gap -> curve around top-right corner
      ..moveTo(gapEndX, top)
      ..lineTo(right - r, top)
      ..arcToPoint(
        Offset(right, top + r),
        radius: Radius.circular(r),
      )
      ..lineTo(right, bottom - r)
      ..arcToPoint(
        Offset(right - r, bottom),
        radius: Radius.circular(r),
      )
      ..lineTo(left + r, bottom)
      ..arcToPoint(
        Offset(left, bottom - r),
        radius: Radius.circular(r),
      )
      ..lineTo(left, top + r)
      ..arcToPoint(
        Offset(left + r, top),
        radius: Radius.circular(r),
      )
      ..lineTo(gapStartX, top);

    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _OpenLegendBorderPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.fillColor != fillColor;
}

/// Top simulated SMS preview banner (preserves existing dev/preview OTP flow
/// styled in the matching Figma Carbon + Electric Blue palette).
class _DevSmsPreviewBanner extends StatelessWidget {
  const _DevSmsPreviewBanner({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xF0101319),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: FigmaOrixoColors.primary.withValues(alpha: 0.7),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: FigmaOrixoColors.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.sms_outlined,
              size: 18,
              color: FigmaOrixoColors.inputFocus,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'پیامک آزمایشی اوریکسوفیت',
                  style: FigmaOrixoType.modam(
                    size: 12,
                    weight: FontWeight.w700,
                    color: FigmaOrixoColors.pureWhite,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      'کد تایید شما: ',
                      style: FigmaOrixoType.modam(
                        size: 12,
                        weight: FontWeight.w400,
                        color: FigmaOrixoColors.textSecondary,
                      ),
                    ),
                    Text(
                      code,
                      textDirection: TextDirection.ltr,
                      style: FigmaOrixoType.sf(
                        size: 14,
                        weight: FontWeight.w700,
                        color: FigmaOrixoColors.inputFocus,
                        letterSpacing: 2.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
