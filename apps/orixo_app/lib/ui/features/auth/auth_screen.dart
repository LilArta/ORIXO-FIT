import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/api_client.dart';
import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/utils/orixo_numerals.dart';
import '../../core/widgets/orixo_motion.dart';
import 'widgets/otp_animated_input.dart';

/// Persian-only Mobile OTP Login Screen:
/// - Circular tactile back button anchored on top-right below iOS Dynamic Island blur.
/// - Top-right notched floating border labels (`شماره موبایل` & `کد تایید ۵ رقمی`)
///   with right-aligned phone icon (`prefixIcon`).
/// - Silky, jump-free distraction-free focus mode for BOTH phone & 5-digit OTP inputs,
///   automatically exiting when tapping iOS PWA keyboard's ✓ Done key or outside.
/// - 5-digit OTP with Video-1 orbit → converge → Volt-Lime ripple checkmark animation.
/// - Strict 2-minute anti-spam resend cooldown synced with Rust backend rate limiter.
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

  // Per-phone 2-minute cooldown tracking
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

    // Check active 2-minute anti-spam cooldown before calling API
    final existingUntil = _cooldownUntilByPhone[digits];
    if (existingUntil != null && existingUntil.isAfter(DateTime.now())) {
      _syncCooldownTimer(digits);
      if (!_otpSent) {
        // User went back to phone step during active cooldown: reopen OTP step
        // without re-sending an SMS!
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
      _startCooldownFor(digits, res.retryAfterSeconds);
      setState(() {
        _otpSent = true;
        _mockSmsCode = res.devOtpPreview;
        _otpCtrl.clear();
        _otpPhase = OtpVisualPhase.entering;
      });
    } on OrixoApiException catch (e) {
      if (!mounted) return;
      if (e.retryAfterSeconds != null && e.retryAfterSeconds! > 0) {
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
    if (clean.length == 5 && !_loading && _otpPhase == OtpVisualPhase.entering) {
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    if (_loading || _otpPhase == OtpVisualPhase.verifying || _otpPhase == OtpVisualPhase.success) {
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

    // Run API verification in parallel with the 1.15s orbit-converge choreography
    final animMinDelay = Future<void>.delayed(const Duration(milliseconds: 1180));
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
          session.user.onboardingCompleted ? '/dashboard' : '/profile-setup',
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

  @override
  Widget build(BuildContext context) {
    final safe = OrixoSafeMetrics.of(context);
    final isVerifyingOrSuccess = _otpPhase == OtpVisualPhase.verifying ||
        _otpPhase == OtpVisualPhase.success;
    final focusOnlyMode =
        (_isPhoneFocused && !_otpSent) || (_isOtpFocused && _otpSent && !isVerifyingOrSuccess);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: CalorieRaysBackground(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Main Auth Card — smoothly anchored in center (zero jump-to-top bug!)
              LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      22,
                      safe.top + 68,
                      22,
                      safe.bottom + 24,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight -
                                safe.top -
                                safe.bottom -
                                92)
                            .clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            child: TactileCarbonCard(
                              padding: EdgeInsets.fromLTRB(
                                focusOnlyMode ? 18 : 22,
                                focusOnlyMode ? 18 : 24,
                                focusOnlyMode ? 18 : 22,
                                focusOnlyMode ? 18 : 24,
                              ),
                              highlightBorder: focusOnlyMode ||
                                  _otpPhase == OtpVisualPhase.success,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Collapsible Header (silky smooth, no abrupt frame jump)
                                  OrixoFocusCollapse(
                                    visible: !focusOnlyMode,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        AnimatedSwitcher(
                                          duration:
                                              const Duration(milliseconds: 260),
                                          child: Align(
                                            key: ValueKey(
                                                'hdr_${_otpSent}_$_otpPhase'),
                                            alignment:
                                                AlignmentDirectional.centerStart,
                                            child: Text(
                                              _otpPhase == OtpVisualPhase.success
                                                  ? 'ورود با موفقیت انجام شد'
                                                  : _otpSent
                                                      ? 'کد تایید را وارد کنید'
                                                      : 'ورود با شماره موبایل',
                                              style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w900,
                                                color: OrixoColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _otpPhase == OtpVisualPhase.success
                                              ? 'شماره موبایل شما تایید شد. در حال ورود به اوریکسوفیت...'
                                              : _otpSent
                                                  ? 'کد ۵ رقمی نمایش‌داده‌شده در بالای صفحه را برای شماره ${_phoneCtrl.text.trim()} وارد کنید.'
                                                  : 'شماره موبایل خود را وارد کنید تا کد تایید ۵ رقمی برایتان ارسال شود.',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            height: 1.55,
                                            color: OrixoColors.textMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 22),
                                      ],
                                    ),
                                  ),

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
                                          hintTextDirection: TextDirection.ltr,
                                          rightIcon: Icons.phone_iphone_rounded,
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

                                  // Error message (collapsible during focus)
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

                                  // Primary CTA + 2-Minute Resend Cooldown
                                  OrixoFocusCollapse(
                                    visible:
                                        !focusOnlyMode && !isVerifyingOrSuccess,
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
                                          const SizedBox(height: 12),
                                          Center(
                                            child: TextButton(
                                              key: const Key('resend_otp_btn'),
                                              onPressed: (_loading ||
                                                      _cooldownRemaining > 0)
                                                  ? null
                                                  : () =>
                                                      _sendOtp(isResend: true),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (_cooldownRemaining > 0) ...[
                                                    const OrixoIcon(
                                                      Icons.timer_outlined,
                                                      size: 16,
                                                      color:
                                                          OrixoColors.textMuted,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      'ارسال مجدد کد تا ${_formatCountdown(_cooldownRemaining)} دیگر',
                                                      style: const TextStyle(
                                                        color: OrixoColors
                                                            .textMuted,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 12.5,
                                                      ),
                                                    ),
                                                  ] else
                                                    const Text(
                                                      'ارسال مجدد کد تایید',
                                                      style: TextStyle(
                                                        color: OrixoColors
                                                            .voltLime,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 13,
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
                    ),
                  );
                },
              ),

              // Top-Right Circular Back Button — cleanly below iPhone Dynamic Island blur
              // and smoothly shifts below the top mock SMS banner when active!
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                top: (_otpSent && _mockSmsCode != null)
                    ? safe.top + 96
                    : safe.top + 8,
                start: 20,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 220),
                  opacity:
                      (focusOnlyMode || isVerifyingOrSuccess) ? 0.0 : 1.0,
                  child: IgnorePointer(
                    ignoring: focusOnlyMode || isVerifyingOrSuccess,
                    child: OrixoBounceTap(
                      child: OrixoCircleBackButton(
                        key: const Key('auth_back_btn'),
                        onPressed: () {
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
                      ),
                    ),
                  ),
                ),
              ),

              // Top Floating Simulated 5-Digit SMS Banner (cleanly below Dynamic Island blur)
              if (_otpSent && _mockSmsCode != null)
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
          ),
        ),
      ),
    );
  }
}
