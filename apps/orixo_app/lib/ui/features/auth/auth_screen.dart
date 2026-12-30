import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/api_client.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/utils/orixo_numerals.dart';

/// Persian-only Mobile OTP Login Screen:
/// - Starts with an EMPTY phone input (user types their own number).
/// - Clean "شماره موبایل" label above the field (never puts "(مثلاً ...)" on the border).
/// - Distraction-free focused typing mode (matching reference image_4.png):
///   while typing in the phone field, ONLY the carbon phone input box stays visible above
///   the keyboard (using a persistent GlobalKey so iOS Safari keyboard never flickers).
///   Closing keyboard / tapping Done returns smoothly to the full login view with "دریافت کد تایید".
/// - Top floating simulated SMS banner showing the 6-digit code for manual entry.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _phoneFocus = FocusNode();
  final _otpFocus = FocusNode();
  final _phoneFieldKey = GlobalKey();

  bool _isPhoneFocused = false;
  bool _otpSent = false;
  String? _mockSmsCode;
  bool _loading = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _phoneFocus.addListener(_handlePhoneFocusChange);
  }

  void _handlePhoneFocusChange() {
    if (!mounted) return;
    if (_isPhoneFocused != _phoneFocus.hasFocus) {
      setState(() => _isPhoneFocused = _phoneFocus.hasFocus);
    }
  }

  @override
  void dispose() {
    _phoneFocus.removeListener(_handlePhoneFocusChange);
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

  Future<void> _sendOtp() async {
    _phoneFocus.unfocus();
    final digits = _normalizedPhoneDigits();
    if (digits.length != 11 || !digits.startsWith('09')) {
      setState(() {
        _errorText = 'لطفاً شماره موبایل ۱۱ رقمی (شروع با 09) وارد کنید.';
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
      setState(() {
        _otpSent = true;
        _mockSmsCode = res.devOtpPreview;
        _otpCtrl.clear();
      });
    } on OrixoApiException catch (e) {
      setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    _otpFocus.unfocus();
    final digits = _normalizedPhoneDigits();
    final code = OrixoNumerals.toLatin(_otpCtrl.text.trim())
        .replaceAll(RegExp(r'[^0-9]'), '');

    if (code.length != 6) {
      setState(() => _errorText = 'لطفاً کد تایید ۶ رقمی بالا را کامل وارد کنید.');
      return;
    }

    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final session = await widget.controller.api.verifyOtp(
        phone: digits,
        code: code,
      );
      await widget.controller.setSession(session);
      if (mounted) {
        context.go(
          session.user.onboardingCompleted ? '/dashboard' : '/profile-setup',
        );
      }
    } on OrixoApiException catch (e) {
      setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final focusOnlyMode = _isPhoneFocused && !_otpSent;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: CalorieRaysBackground(
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: focusOnlyMode ? 32 : 24,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Back pill (hidden during focused phone typing)
                          if (!focusOnlyMode) ...[
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TactilePillButton(
                                height: 42,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                onPressed: () {
                                  if (_otpSent) {
                                    setState(() {
                                      _otpSent = false;
                                      _mockSmsCode = null;
                                      _errorText = null;
                                    });
                                  } else {
                                    context.go('/intro');
                                  }
                                },
                                child: const OrixoArrowIcon(
                                  isForward: false,
                                  color: OrixoColors.textPrimary,
                                  size: 20,
                                  strokeWidth: 2.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Single persistent carbon card so the TextField NEVER remounts
                          // when entering/exiting distraction-free focused typing mode.
                          TactileCarbonCard(
                            padding: EdgeInsets.fromLTRB(
                              focusOnlyMode ? 16 : 22,
                              focusOnlyMode ? 14 : 22,
                              focusOnlyMode ? 16 : 22,
                              focusOnlyMode ? 16 : 22,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!focusOnlyMode) ...[
                                  Text(
                                    _otpSent
                                        ? 'کد تایید را وارد کنید'
                                        : 'ورود با شماره موبایل',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: OrixoColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _otpSent
                                        ? 'کد ۶ رقمی نمایش‌داده‌شده در بالای صفحه را برای شماره ${_phoneCtrl.text.trim()} وارد کنید.'
                                        : 'شماره موبایل خود را وارد کنید تا کد تایید برایتان ارسال شود.',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.5,
                                      color: OrixoColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],

                                if (!_otpSent) ...[
                                  const Text(
                                    'شماره موبایل',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: OrixoColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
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
                                      onSubmitted: (_) => _phoneFocus.unfocus(),
                                      decoration: InputDecoration(
                                        hintText: '09123456789',
                                        hintTextDirection: TextDirection.ltr,
                                        hintStyle: const TextStyle(
                                          color: OrixoColors.textMuted,
                                          fontSize: 16,
                                          letterSpacing: 1.2,
                                        ),
                                        counterText: '',
                                        suffixIcon: const OrixoIcon(
                                          Icons.phone_iphone_rounded,
                                          color: OrixoColors.textMuted,
                                          size: 20,
                                        ),
                                        filled: true,
                                        fillColor: const Color(0xFF0A0D08),
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 15,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(18),
                                          borderSide: const BorderSide(
                                            color: OrixoColors.borderSubtle,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(18),
                                          borderSide: const BorderSide(
                                            color: OrixoColors.borderSubtle,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(18),
                                          borderSide: const BorderSide(
                                            color: OrixoColors.voltLime,
                                            width: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  const Text(
                                    'کد تایید ۶ رقمی',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: OrixoColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    key: const Key('otp_input_field'),
                                    controller: _otpCtrl,
                                    focusNode: _otpFocus,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    textDirection: TextDirection.ltr,
                                    maxLength: 6,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 8,
                                      color: OrixoColors.textPrimary,
                                    ),
                                    textAlign: TextAlign.center,
                                    onSubmitted: (_) => _verifyOtp(),
                                    decoration: const InputDecoration(
                                      hintText: '• • • • • •',
                                      counterText: '',
                                      prefixIcon: OrixoIcon(
                                        Icons.lock_outline_rounded,
                                        color: OrixoColors.voltLime,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],

                                if (!focusOnlyMode && _errorText != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    _errorText!,
                                    style: const TextStyle(
                                      color: Color(0xFFFF6B6B),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],

                                if (!focusOnlyMode) ...[
                                  const SizedBox(height: 20),
                                  TactileVoltButton(
                                    key: Key(_otpSent ? 'verify_otp_btn' : 'send_otp_btn'),
                                    onPressed: _loading
                                        ? null
                                        : (_otpSent ? _verifyOtp : _sendOtp),
                                    child: _loading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: OrixoColors.textOnVolt,
                                            ),
                                          )
                                        : Text(
                                            _otpSent
                                                ? 'تایید و ورود'
                                                : 'دریافت کد تایید',
                                          ),
                                  ),
                                  if (_otpSent) ...[
                                    const SizedBox(height: 12),
                                    TextButton(
                                      onPressed: _loading ? null : _sendOtp,
                                      child: const Text(
                                        'ارسال مجدد کد تایید',
                                        style: TextStyle(
                                          color: OrixoColors.voltLime,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Top Floating Simulated SMS Banner (User types code manually!)
                if (_otpSent && _mockSmsCode != null)
                  Positioned(
                    top: 12,
                    left: 16,
                    right: 16,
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
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 3,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
