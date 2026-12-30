import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/api_client.dart';
import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/utils/orixo_numerals.dart';
import '../../core/widgets/orixo_motion.dart';
import 'widgets/auth_energy_hero.dart';
import 'widgets/auth_otp_hero.dart';
import 'widgets/otp_animated_input.dart';

/// Persian-only Dual-Stage Mobile OTP Login Screen:
/// - Stage 1 (Phone Entry): Dark 3D athletic hero photo + 4 spatial floating frosted-glass pills
///   with gyroscope/mouse parallax + "خوش اومدی به ORIXO-FIT" + distraction-free Focus Mode.
/// - Stage 2 (5-Digit OTP): Distinct Dot-Matrix glowing backdrop (zero torso photo / zero pills)
///   + 3D Carbon Security Shield with radar waves & rotating orbit + white Edit Pencil button
///   to change phone number + in-place 5-digit OTP card (never detaches on focus) + Video-1
///   orbit → converge → checkmark choreography + subtle small non-bold resend link.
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
  final _phoneFieldKey = GlobalKey();
  final _otpFieldKey = GlobalKey();

  bool _isPhoneFocused = false;
  bool _isOtpFocused = false;
  bool _otpSent = false;
  String? _mockSmsCode;
  bool _loading = false;
  String? _errorText;
  OtpVisualPhase _otpPhase = OtpVisualPhase.entering;

  // Per-phone cooldown tracking (controlled live from /admin settings)
  final Map<String, DateTime> _cooldownUntilByPhone = {};
  Timer? _cooldownTimer;
  int _cooldownRemaining = 0;

  @override
  void initState() {
    super.initState();
    _phoneFocus.addListener(_handleFocusChange);
    _otpFocus.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!mounted) return;
    final phoneF = _phoneFocus.hasFocus;
    final otpF = _otpFocus.hasFocus;
    if (_isPhoneFocused != phoneF || _isOtpFocused != otpF) {
      setState(() {
        _isPhoneFocused = phoneF;
        _isOtpFocused = otpF;
      });
    }
  }

  @override
  void onExternalKeyboardDismissed() {
    if (!mounted) return;
    if (_phoneFocus.hasFocus) _phoneFocus.unfocus();
    if (_otpFocus.hasFocus) _otpFocus.unfocus();
    if (_isPhoneFocused || _isOtpFocused) {
      setState(() {
        _isPhoneFocused = false;
        _isOtpFocused = false;
      });
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _phoneFocus.removeListener(_handleFocusChange);
    _otpFocus.removeListener(_handleFocusChange);
    _phoneFocus.dispose();
    _otpFocus.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  String _normalizedPhoneDigits() {
    final latin = OrixoNumerals.toLatin(_phoneCtrl.text.trim());
    return latin.replaceAll(RegExp(r'[^0-9]'), '');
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
    if (mounted) {
      setState(() => _cooldownRemaining = initial);
    }
    if (initial <= 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final rem = calcRemaining();
      setState(() => _cooldownRemaining = rem);
      if (rem <= 0) {
        timer.cancel();
      }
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
        _errorText = 'لطفاً شماره موبایل ۱۱ رقمی (شروع با 09) وارد کنید.';
      });
      return;
    }

    final cfg = widget.controller.adminConfig;

    // Live Owner Admin controls: ban check & registration gate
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

    // Check active anti-spam cooldown when enabled in Owner Admin Panel
    if (cfg.enforceOtpCooldown) {
      final existingUntil = _cooldownUntilByPhone[digits];
      if (existingUntil != null && existingUntil.isAfter(DateTime.now())) {
        _syncCooldownTimer(digits);
        if (!_otpSent) {
          setState(() {
            _otpSent = true;
            _errorText = null;
            _otpPhase = OtpVisualPhase.entering;
          });
          return;
        }
        setState(() {
          _errorText =
              'برای دریافت مجدد کد تایید لطفاً تا پایان زمان ${_formatCountdown(_cooldownRemaining)} صبر کنید.';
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
        _otpPhase = OtpVisualPhase.entering;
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
    if (_otpPhase == OtpVisualPhase.error || _errorText != null) {
      setState(() {
        _otpPhase = OtpVisualPhase.entering;
        _errorText = null;
      });
    }
    // Auto-verify as soon as all 5 digits are entered (Video 1 flow)
    if (clean.length == 5 &&
        !_loading &&
        _otpPhase == OtpVisualPhase.entering) {
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    if (_loading ||
        _otpPhase == OtpVisualPhase.verifying ||
        _otpPhase == OtpVisualPhase.success) {
      return;
    }
    _otpFocus.unfocus();
    final digits = _normalizedPhoneDigits();
    final code = OrixoNumerals.toLatin(_otpCtrl.text.trim())
        .replaceAll(RegExp(r'[^0-9]'), '');

    if (code.length != 5) {
      setState(() {
        _otpPhase = OtpVisualPhase.error;
        _errorText = 'لطفاً کد تایید ۵ رقمی بالا را کامل وارد کنید.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorText = null;
      _otpPhase = OtpVisualPhase.verifying;
    });

    final animMinDelay =
        Future<void>.delayed(const Duration(milliseconds: 1180));
    try {
      final session = await widget.controller.api.verifyOtp(
        phone: digits,
        code: code,
      );
      await animMinDelay;
      if (!mounted) return;

      setState(() {
        _otpPhase = OtpVisualPhase.success;
        _mockSmsCode = null;
      });

      await widget.controller.setSession(session);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (mounted) {
        context.go(
          widget.controller.isOnboardingComplete
              ? '/dashboard'
              : '/profile-setup',
        );
      }
    } on OrixoApiException catch (e) {
      await animMinDelay;
      if (!mounted) return;
      setState(() {
        _otpPhase = OtpVisualPhase.error;
        _errorText = e.message;
        _loading = false;
      });
    } catch (_) {
      await animMinDelay;
      if (!mounted) return;
      setState(() {
        _otpPhase = OtpVisualPhase.error;
        _errorText = 'خطا در تایید کد. لطفاً دوباره تلاش کنید.';
        _loading = false;
      });
    }
  }

  Widget _buildForegroundContent(OrixoSafeMetrics safe, bool focusOnlyMode,
      bool isVerifyingOrSuccess, bool showMockBanner) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Main Content Scroll Area
        LayoutBuilder(
          builder: (context, constraints) {
            double topSpacer;
            final otpKeyboardActive = _otpSent &&
                (_isOtpFocused || MediaQuery.viewInsetsOf(context).bottom > 40);
            if (_otpSent) {
              // Stage 2 (OTP): lifts cleanly so ALL 5 tiles stay completely ABOVE the iOS keyboard!
              if (otpKeyboardActive) {
                topSpacer = showMockBanner ? (safe.top + 82) : (safe.top + 28);
              } else {
                topSpacer = showMockBanner ? (safe.top + 96) : (safe.top + 64);
              }
            } else {
              // Stage 1 (Phone): anchored below floating glass pills, stable during Focus Mode
              final normalTop = (constraints.maxHeight * 0.43)
                  .clamp(safe.top + 278.0, 400.0);
              final maxFocusTop = (constraints.maxHeight - 136.0)
                  .clamp(safe.top + 230.0, 472.0);
              final focusTop = math.min(normalTop + 72.0, maxFocusTop);
              topSpacer = focusOnlyMode ? focusTop : normalTop;
            }

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.fromLTRB(
                  22,
                  topSpacer,
                  22,
                  safe.bottom + 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // STAGE 1 GREETING vs STAGE 2 SECURITY SHIELD RADAR HERO
                        if (!_otpSent)
                          OrixoFocusCollapse(
                            visible: !focusOnlyMode,
                            child: const Padding(
                              padding: EdgeInsets.only(
                                right: 4,
                                left: 4,
                                bottom: 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'خوش اومدی به',
                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900,
                                      color: OrixoColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'ORIXO-FIT',
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 33,
                                      height: 1.12,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.4,
                                      color: OrixoColors.voltLime,
                                      shadows: [
                                        Shadow(
                                          color: Color(0x58C2FF0A),
                                          blurRadius: 24,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          AnimatedPadding(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            padding: EdgeInsets.only(
                              bottom: otpKeyboardActive ? 10 : 14,
                            ),
                            child: Column(
                              children: [
                                AuthSecurityShieldRadar(
                                  compact: otpKeyboardActive,
                                ),
                                SizedBox(height: otpKeyboardActive ? 4 : 6),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 240),
                                  child: Text(
                                    _otpPhase == OtpVisualPhase.success
                                        ? 'ورود با موفقیت انجام شد'
                                        : 'تایید هویت سریع',
                                    key: ValueKey('otp_title_$_otpPhase'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: otpKeyboardActive ? 18 : 20,
                                      fontWeight: FontWeight.w900,
                                      color: OrixoColors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (!otpKeyboardActive) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    _otpPhase == OtpVisualPhase.success
                                        ? 'در حال ورود به اوریکسوفیت...'
                                        : 'کد ۵ رقمی پیامک‌شده را وارد کنید',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: OrixoColors.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                        // Frosted-Glass Tactile Carbon 3D Card (NO outer neon border;
                        // in Stage 2 it stays completely intact in place on OTP focus!)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                              padding: EdgeInsets.fromLTRB(
                                focusOnlyMode ? 18 : 22,
                                focusOnlyMode ? 18 : 22,
                                focusOnlyMode ? 18 : 22,
                                focusOnlyMode ? 18 : 22,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xD4141911),
                                    Color(0xEE080B07),
                                  ],
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0xE0000000),
                                    offset: Offset(6, 12),
                                    blurRadius: 28,
                                  ),
                                  BoxShadow(
                                    color: Color(0x14C2FF0A),
                                    offset: Offset(-2, -2),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Input Area: Phone OR 5-Digit Animated OTP
                                    if (!_otpSent)
                                      KeyedSubtree(
                                        key: _phoneFieldKey,
                                        child: TextField(
                                          key: const Key('phone_input_field'),
                                          controller: _phoneCtrl,
                                          focusNode: _phoneFocus,
                                          keyboardType: TextInputType.phone,
                                          textInputAction: TextInputAction.done,
                                          textDirection: TextDirection.ltr,
                                          maxLength: 11,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.4,
                                            color: OrixoColors.textPrimary,
                                          ),
                                          onEditingComplete: () =>
                                              _phoneFocus.unfocus(),
                                          onSubmitted: (_) =>
                                              _phoneFocus.unfocus(),
                                          decoration:
                                              buildOrixoNotchedInputDecoration(
                                            labelText: 'شماره موبایل',
                                            hintText: '09123456789',
                                            hintTextDirection:
                                                TextDirection.ltr,
                                            rightIcon:
                                                Icons.phone_iphone_rounded,
                                            focused: _isPhoneFocused,
                                          ),
                                        ),
                                      )
                                    else
                                      OrixoAnimatedOtpBox(
                                        controller: _otpCtrl,
                                        focusNode: _otpFocus,
                                        fieldKey: _otpFieldKey,
                                        phase: _otpPhase,
                                        onChanged: _handleOtpChanged,
                                        onSubmitted: () => _otpFocus.unfocus(),
                                      ),

                                    // Error message
                                    OrixoFocusCollapse(
                                      visible:
                                          !focusOnlyMode && _errorText != null,
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: Text(
                                          _errorText ?? '',
                                          style: const TextStyle(
                                            color: Color(0xFFFF6B6B),
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Primary CTA + Subtle Small Non-Bold Resend Link
                                    OrixoFocusCollapse(
                                      visible: !focusOnlyMode &&
                                          !isVerifyingOrSuccess,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          const SizedBox(height: 20),
                                          OrixoBounceTap(
                                            enabled: !_loading,
                                            child: TactileVoltButton(
                                              key: Key(_otpSent
                                                  ? 'verify_otp_btn'
                                                  : 'send_otp_btn'),
                                              onPressed: _loading
                                                  ? null
                                                  : (_otpSent
                                                      ? _verifyOtp
                                                      : () => _sendOtp()),
                                              child: _loading
                                                  ? const SizedBox(
                                                      width: 22,
                                                      height: 22,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2.5,
                                                        color: OrixoColors
                                                            .textOnVolt,
                                                      ),
                                                    )
                                                  : Text(
                                                      _otpSent
                                                          ? 'تایید و ورود'
                                                          : 'دریافت کد تایید',
                                                    ),
                                            ),
                                          ),
                                          if (_otpSent) ...[
                                            const SizedBox(height: 8),
                                            Center(
                                              child: TextButton(
                                                key:
                                                    const Key('resend_otp_btn'),
                                                style: TextButton.styleFrom(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  minimumSize: const Size(0, 30),
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                ),
                                                onPressed: (_loading ||
                                                        _cooldownRemaining > 0)
                                                    ? null
                                                    : () => _sendOtp(
                                                        isResend: true),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    if (_cooldownRemaining >
                                                        0) ...[
                                                      const OrixoIcon(
                                                        Icons.timer_outlined,
                                                        size: 13,
                                                        color: OrixoColors
                                                            .textMuted,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        'ارسال مجدد کد تا ${_formatCountdown(_cooldownRemaining)} دیگر',
                                                        style: const TextStyle(
                                                          color: OrixoColors
                                                              .textMuted,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 11,
                                                        ),
                                                      ),
                                                    ] else
                                                      const Text(
                                                        'ارسال مجدد کد تایید',
                                                        style: TextStyle(
                                                          color: OrixoColors
                                                              .textSecondary,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 11.5,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
          },
        ),

        // Top-Right Circular Action Button:
        // - Stage 1 (Phone): Bold Back Arrow (→) to /intro
        // - Stage 2 (OTP): Crisp White Edit Pencil (✎) to edit phone number!
        AnimatedPositionedDirectional(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          top: showMockBanner ? safe.top + 96 : safe.top + 8,
          start: 20,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: (focusOnlyMode || isVerifyingOrSuccess) ? 0.0 : 1.0,
            child: IgnorePointer(
              ignoring: focusOnlyMode || isVerifyingOrSuccess,
              child: OrixoBounceTap(
                child: SizedBox(
                  key: const Key('auth_back_btn'),
                  width: 46,
                  height: 46,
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
                        onTap: () {
                          if (_otpSent) {
                            setState(() {
                              _otpSent = false;
                              _mockSmsCode = null;
                              _errorText = null;
                              _otpPhase = OtpVisualPhase.entering;
                            });
                          } else {
                            context.go('/intro');
                          }
                        },
                        customBorder: const CircleBorder(),
                        splashColor: const Color(0x24C2FF0A),
                        highlightColor: const Color(0x16C2FF0A),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: ScaleTransition(scale: anim, child: child),
                            ),
                            child: _otpSent
                                ? const OrixoIcon(
                                    Icons.edit_rounded,
                                    key: ValueKey('edit_phone_pencil_icon'),
                                    size: 19,
                                    color: OrixoColors.textPrimary,
                                  )
                                : const OrixoArrowIcon(
                                    key: ValueKey('back_intro_arrow_icon'),
                                    isForward: false,
                                    color: OrixoColors.textPrimary,
                                    size: 20,
                                    strokeWidth: 2.8,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Top Floating Simulated 5-Digit SMS Banner (cleanly below Dynamic Island blur)
        if (showMockBanner)
          Positioned(
            top: safe.top + 8,
            left: 16,
            right: 16,
            child: TweenAnimationBuilder<double>(
              key: ValueKey('sms_banner_$_mockSmsCode'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutBack,
              builder: (context, v, child) => Opacity(
                opacity: v.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1.0 - v) * -28),
                  child: child,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    key: const Key('mock_otp_top_banner'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1D2614), Color(0xFF0E130A)],
                      ),
                      border: Border.all(
                        color: OrixoColors.voltLime,
                        width: 1.4,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xCC000000),
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                        BoxShadow(
                          color: Color(0x33C2FF0A),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: const Color(0x26C2FF0A),
                          ),
                          child: const Center(
                            child: OrixoIcon(
                              Icons.sms_rounded,
                              color: OrixoColors.voltLime,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'پیامک آزمایشی اوریکسوفیت',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: OrixoColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Text(
                                    'کد تایید شما: ',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: OrixoColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    _mockSmsCode!,
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 3.5,
                                      color: OrixoColors.voltLime,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final safe = OrixoSafeMetrics.of(context);
    final isVerifyingOrSuccess = _otpPhase == OtpVisualPhase.verifying ||
        _otpPhase == OtpVisualPhase.success;
    // Focus mode applies ONLY to Stage 1 (Phone Entry).
    // Stage 2 (5-Digit OTP) stays cleanly intact inside its card!
    final focusOnlyMode = _isPhoneFocused && !_otpSent;
    final showMockBanner = _otpSent && _mockSmsCode != null;

    final foreground = _buildForegroundContent(
      safe,
      focusOnlyMode,
      isVerifyingOrSuccess,
      showMockBanner,
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: OrixoColors.bgObsidian,
        body: _otpSent
            ? Stack(
                fit: StackFit.expand,
                children: [
                  // Stage 2: Unified Glowing Dot-Matrix Backdrop (NO floating pills!)
                  const AuthDotMatrixBackdrop(),
                  foreground,
                ],
              )
            : AuthParallaxHost(
                topOffset: safe.top + 76,
                dimPills: false,
                child: foreground,
              ),
      ),
    );
  }
}
