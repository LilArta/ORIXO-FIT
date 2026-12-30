import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';

/// Bilingual Dual-Mode Auth Screen:
/// - Persian (FA): Mobile number + Dev Mock OTP banner at top (SMS-ready)
/// - English (EN): Username + Email + Password (Argon2id)
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // FA OTP state
  final _phoneCtrl = TextEditingController(text: '09123456789');
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  String? _devOtpBanner;

  // EN Email/Username state
  bool _isRegisterMode = true;
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = false;
  String? _errorText;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final res = await widget.controller.api.requestOtp(
        phone: _phoneCtrl.text.trim(),
        language: 'fa',
      );
      setState(() {
        _otpSent = true;
        _devOtpBanner = res.devOtpPreview;
      });
    } on OrixoApiException catch (e) {
      setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final session = await widget.controller.api.verifyOtp(
        phone: _phoneCtrl.text.trim(),
        code: _otpCtrl.text.trim(),
      );
      await widget.controller.setSession(session);
      if (mounted) {
        context.go(session.user.onboardingCompleted ? '/dashboard' : '/profile-setup');
      }
    } on OrixoApiException catch (e) {
      setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitEnglishAuth() async {
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final session = _isRegisterMode
          ? await widget.controller.api.registerEmail(
              username: _usernameCtrl.text.trim(),
              email: _emailCtrl.text.trim(),
              password: _passwordCtrl.text,
              language: 'en',
            )
          : await widget.controller.api.loginEmail(
              identifier: _identifierCtrl.text.trim(),
              password: _passwordCtrl.text,
            );
      await widget.controller.setSession(session);
      if (mounted) {
        context.go(session.user.onboardingCompleted ? '/dashboard' : '/profile-setup');
      }
    } on OrixoApiException catch (e) {
      setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: CalorieRaysBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: ListenableBuilder(
                  listenable: widget.controller,
                  builder: (context, _) {
                    final isFa = widget.controller.isPersian;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Bar: Back + Language Switcher
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TactilePillButton(
                              height: 40,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              onPressed: () => context.go('/intro'),
                              child: const OrixoArrowIcon(
                                isForward: false,
                                color: OrixoColors.textPrimary,
                                size: 20,
                                strokeWidth: 2.8,
                              ),
                            ),
                            TactilePillButton(
                              height: 40,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              selected: true,
                              onPressed: () {
                                setState(() {
                                  _errorText = null;
                                  _otpSent = false;
                                  _devOtpBanner = null;
                                });
                                widget.controller.setLanguage(isFa ? 'en' : 'fa');
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const OrixoIcon(
                                    Icons.translate_rounded,
                                    size: 16,
                                    color: OrixoColors.voltLime,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isFa ? 'English' : 'فارسی',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: OrixoColors.voltLime,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Dev Mock OTP Auto-Fill Banner at Top (FA Mode)
                        if (isFa && _devOtpBanner != null) ...[
                          GestureDetector(
                            onTap: () {
                              _otpCtrl.text = _devOtpBanner!;
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: const LinearGradient(
                                  colors: [
                                    OrixoColors.voltLimeLight,
                                    OrixoColors.voltLimeDeep,
                                  ],
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x44C2FF0A),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const OrixoIcon(
                                    Icons.sms_rounded,
                                    color: OrixoColors.textOnVolt,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.devOtpBannerTitle,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: OrixoColors.textOnVolt,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          l10n.devOtpTapFill(_devOtpBanner!),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            color: OrixoColors.textOnVolt,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        TactileCarbonCard(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                isFa
                                    ? l10n.loginTitleFa
                                    : (_isRegisterMode
                                        ? l10n.registerTitleEn
                                        : l10n.loginTitleEn),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: OrixoColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 18),

                              if (isFa) ...[
                                TextField(
                                  controller: _phoneCtrl,
                                  keyboardType: TextInputType.phone,
                                  textDirection: TextDirection.ltr,
                                  decoration: InputDecoration(
                                    labelText: l10n.phoneLabel,
                                    prefixIcon: const OrixoIcon(
                                      Icons.phone_iphone_rounded,
                                      color: OrixoColors.voltLime,
                                    ),
                                  ),
                                ),
                                if (_otpSent) ...[
                                  const SizedBox(height: 14),
                                  TextField(
                                    controller: _otpCtrl,
                                    keyboardType: TextInputType.number,
                                    textDirection: TextDirection.ltr,
                                    maxLength: 6,
                                    decoration: InputDecoration(
                                      labelText: l10n.otpCodeLabel,
                                      counterText: '',
                                      prefixIcon: const OrixoIcon(
                                        Icons.lock_clock_rounded,
                                        color: OrixoColors.voltLime,
                                      ),
                                    ),
                                  ),
                                ],
                              ] else ...[
                                if (_isRegisterMode) ...[
                                  TextField(
                                    controller: _usernameCtrl,
                                    decoration: InputDecoration(
                                      labelText: l10n.usernameLabel,
                                      prefixIcon: const OrixoIcon(
                                        Icons.person_outline_rounded,
                                        color: OrixoColors.voltLime,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      labelText: l10n.emailLabel,
                                      prefixIcon: const OrixoIcon(
                                        Icons.alternate_email_rounded,
                                        color: OrixoColors.voltLime,
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  TextField(
                                    controller: _identifierCtrl,
                                    decoration: InputDecoration(
                                      labelText: l10n.identifierLabel,
                                      prefixIcon: const OrixoIcon(
                                        Icons.person_outline_rounded,
                                        color: OrixoColors.voltLime,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _passwordCtrl,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: l10n.passwordLabel,
                                    prefixIcon: const OrixoIcon(
                                      Icons.key_rounded,
                                      color: OrixoColors.voltLime,
                                    ),
                                  ),
                                ),
                              ],

                              if (_errorText != null) ...[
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

                              const SizedBox(height: 20),
                              TactileVoltButton(
                                onPressed: _loading
                                    ? null
                                    : () {
                                        if (isFa) {
                                          if (_otpSent) {
                                            _verifyOtp();
                                          } else {
                                            _sendOtp();
                                          }
                                        } else {
                                          _submitEnglishAuth();
                                        }
                                      },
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
                                        isFa
                                            ? (_otpSent
                                                ? l10n.verifyOtpBtn
                                                : l10n.sendOtpBtn)
                                            : (_isRegisterMode
                                                ? l10n.registerBtn
                                                : l10n.loginBtn),
                                      ),
                              ),

                              if (!isFa) ...[
                                const SizedBox(height: 14),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _isRegisterMode = !_isRegisterMode;
                                      _errorText = null;
                                    });
                                  },
                                  child: Text(
                                    _isRegisterMode
                                        ? l10n.switchToLogin
                                        : l10n.switchToRegister,
                                    style: const TextStyle(
                                      color: OrixoColors.voltLime,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
