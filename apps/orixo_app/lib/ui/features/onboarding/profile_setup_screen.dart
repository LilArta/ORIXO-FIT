import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/widgets/orixo_motion.dart';

/// Profile Setup Screen:
/// - Smooth distraction-free focus mode when typing Display Name (same fluid UX as Phone Login,
///   with top-right notched border label & instant exit on iOS keyboard ✓ Done).
/// - Male / Female 3D rig choice (triggers silent background asset pre-cache without any loading page).
/// - Height, Weight & live BMI + Fitness Level + Push-up capability & Joint sensitivities
///   (light jumping question removed per user request).
/// - Navigates directly to `/dashboard` (System Awakening screen removed; caching runs silently in background).
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen>
    with WidgetsBindingObserver, OrixoKeyboardDismissMixin {
  final _nameCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  final _nameFieldKey = GlobalKey();

  bool _isNameFocused = false;
  late String _gender;
  double _heightCm = 178;
  double _weightKg = 82;
  String _fitnessLevel = 'beginner';
  bool _canDoJumping = true;
  bool _canDoStandardPushups = false;
  final Set<String> _joints = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.controller.user;
    _gender = existing?.gender ?? widget.controller.selectedGender;
    if (existing?.displayName != null && existing!.displayName!.isNotEmpty) {
      _nameCtrl.text = existing.displayName!;
    }
    if (existing?.heightCm != null) {
      _heightCm = existing!.heightCm!.toDouble().clamp(135.0, 220.0);
    }
    if (existing?.weightKg != null) {
      _weightKg = existing!.weightKg!.clamp(40.0, 180.0);
    }
    if (existing != null) {
      _fitnessLevel = existing.fitnessLevel;
      _canDoJumping = existing.canDoJumping;
      _canDoStandardPushups = existing.canDoStandardPushups;
      _joints.addAll(existing.jointSensitivities);
    }
    _nameFocus.addListener(_handleNameFocusChange);
  }

  void _handleNameFocusChange() {
    if (!mounted) return;
    final focused = _nameFocus.hasFocus;
    if (_isNameFocused != focused) {
      setState(() => _isNameFocused = focused);
    }
  }

  @override
  void onExternalKeyboardDismissed() {
    if (!mounted) return;
    if (_nameFocus.hasFocus) _nameFocus.unfocus();
    if (_isNameFocused) {
      setState(() => _isNameFocused = false);
    }
  }

  @override
  void dispose() {
    _nameFocus.removeListener(_handleNameFocusChange);
    _nameFocus.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  double get _bmi {
    final hm = _heightCm / 100.0;
    return _weightKg / (hm * hm);
  }

  Future<void> _submit() async {
    _nameFocus.unfocus();
    setState(() => _saving = true);
    try {
      // Triggers silent background 3D asset pre-cache for selected gender
      await widget.controller.setGender(_gender);
      await widget.controller.completeOnboarding(
        displayName: _nameCtrl.text.trim().isEmpty
            ? 'شکارچی'
            : _nameCtrl.text.trim(),
        gender: _gender,
        heightCm: _heightCm.round(),
        weightKg: double.parse(_weightKg.toStringAsFixed(1)),
        fitnessLevel: _fitnessLevel,
        canDoJumping: _canDoJumping,
        canDoStandardPushups: _canDoStandardPushups,
        jointSensitivities: _joints.toList(),
      );
      if (mounted) {
        // Enter dashboard directly — gender 3D assets pre-cache silently in background
        context.go('/dashboard');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final safe = OrixoSafeMetrics.of(context);
    final focusOnlyMode = _isNameFocused;

    final jointOptions = [
      ('wrist', l10n.jointWrist),
      ('elbow_arm', l10n.jointArm),
      ('shoulder', l10n.jointShoulder),
      ('knee', l10n.jointKnee),
      ('ankle', l10n.jointAnkle),
      ('lower_back', l10n.jointBack),
    ];

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: CalorieRaysBackground(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  safe.top + 14,
                  20,
                  safe.bottom + 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight -
                            safe.top -
                            safe.bottom -
                            38)
                        .clamp(0.0, double.infinity),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Page Heading (collapses smoothly during focused name typing)
                          OrixoFocusCollapse(
                            visible: !focusOnlyMode,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.profileSetupTitle,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: OrixoColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.profileSetupSubtitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: OrixoColors.textMuted,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 18),
                              ],
                            ),
                          ),

                          // Display Name (focused distraction-free box) & Gender Selection
                          TactileCarbonCard(
                            highlightBorder: false,
                            showBorder: !focusOnlyMode,
                            padding: EdgeInsets.all(focusOnlyMode ? 18 : 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                KeyedSubtree(
                                  key: _nameFieldKey,
                                  child: TextField(
                                    key: const Key('profile_name_field'),
                                    controller: _nameCtrl,
                                    focusNode: _nameFocus,
                                    textInputAction: TextInputAction.done,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: OrixoColors.textPrimary,
                                    ),
                                    onEditingComplete: () =>
                                        _nameFocus.unfocus(),
                                    onSubmitted: (_) => _nameFocus.unfocus(),
                                    decoration:
                                        buildOrixoNotchedInputDecoration(
                                      labelText: l10n.displayNameLabel,
                                      hintText: 'نام یا لقب ورزشی شما',
                                      rightIcon: Icons.badge_outlined,
                                      focused: _isNameFocused,
                                    ),
                                  ),
                                ),
                                OrixoFocusCollapse(
                                  visible: !focusOnlyMode,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 14),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: OrixoBounceTap(
                                            child: TactilePillButton(
                                              key: const Key('gender_male_btn'),
                                              selected: _gender == 'male',
                                              onPressed: () => setState(
                                                  () => _gender = 'male'),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  OrixoIcon(
                                                    Icons.male_rounded,
                                                    color: _gender == 'male'
                                                        ? OrixoColors.voltLime
                                                        : OrixoColors.textMuted,
                                                    size: 19,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    l10n.maleLabel,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: _gender == 'male'
                                                          ? OrixoColors.voltLime
                                                          : OrixoColors
                                                              .textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: OrixoBounceTap(
                                            child: TactilePillButton(
                                              key: const Key(
                                                  'gender_female_btn'),
                                              selected: _gender == 'female',
                                              onPressed: () => setState(
                                                  () => _gender = 'female'),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  OrixoIcon(
                                                    Icons.female_rounded,
                                                    color: _gender == 'female'
                                                        ? OrixoColors.voltLime
                                                        : OrixoColors.textMuted,
                                                    size: 19,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    l10n.femaleLabel,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: _gender == 'female'
                                                          ? OrixoColors.voltLime
                                                          : OrixoColors
                                                              .textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Remaining Cards (collapse smoothly while typing Name)
                          OrixoFocusCollapse(
                            visible: !focusOnlyMode,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 14),

                                // Height, Weight & Live BMI
                                TactileCarbonCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${l10n.heightLabel}: ${_heightCm.round()}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0x26C2FF0A),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                  color: OrixoColors
                                                      .borderLimeSoft),
                                            ),
                                            child: Text(
                                              l10n.bmiReadout(
                                                  _bmi.toStringAsFixed(1)),
                                              style: const TextStyle(
                                                color: OrixoColors.voltLime,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Slider(
                                        value: _heightCm,
                                        min: 135,
                                        max: 220,
                                        activeColor: OrixoColors.voltLime,
                                        onChanged: (v) =>
                                            setState(() => _heightCm = v),
                                      ),
                                      Text(
                                        '${l10n.weightLabel}: ${_weightKg.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                      Slider(
                                        value: _weightKg,
                                        min: 40,
                                        max: 180,
                                        activeColor: OrixoColors.voltLime,
                                        onChanged: (v) =>
                                            setState(() => _weightKg = v),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        l10n.fitnessLevelLabel,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: OrixoColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          ('beginner', l10n.levelBeginner),
                                          (
                                            'intermediate',
                                            l10n.levelIntermediate
                                          ),
                                          ('advanced', l10n.levelAdvanced),
                                        ].map((item) {
                                          final selected =
                                              _fitnessLevel == item.$1;
                                          return Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 3),
                                              child: OrixoBounceTap(
                                                child: TactilePillButton(
                                                  height: 40,
                                                  padding: const EdgeInsets
                                                      .symmetric(horizontal: 6),
                                                  selected: selected,
                                                  onPressed: () => setState(() =>
                                                      _fitnessLevel = item.$1),
                                                  child: Text(
                                                    item.$2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: selected
                                                          ? OrixoColors.voltLime
                                                          : OrixoColors
                                                              .textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Capabilities & Joint Sensitivities (Light Jumping question removed)
                                TactileCarbonCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        l10n.capabilitiesHeading,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: OrixoColors.voltLime,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              l10n.canJumpQuestion,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                height: 1.45,
                                                color: OrixoColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          OrixoCapsuleSwitch(
                                            value: _canDoJumping,
                                            onChanged: (v) => setState(
                                                () => _canDoJumping = v),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              l10n.canPushupQuestion,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                height: 1.45,
                                                color: OrixoColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          OrixoCapsuleSwitch(
                                            value: _canDoStandardPushups,
                                            onChanged: (v) => setState(() =>
                                                _canDoStandardPushups = v),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      const Divider(
                                          color: OrixoColors.borderSubtle),
                                      const SizedBox(height: 6),
                                      Text(
                                        l10n.jointSensitivitiesLabel,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: OrixoColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: jointOptions.map((item) {
                                          final selected =
                                              _joints.contains(item.$1);
                                          return FilterChip(
                                            selected: selected,
                                            selectedColor:
                                                const Color(0x33C2FF0A),
                                            checkmarkColor:
                                                OrixoColors.voltLime,
                                            backgroundColor:
                                                OrixoColors.carbonBottom,
                                            side: BorderSide(
                                              color: selected
                                                  ? OrixoColors.voltLime
                                                  : OrixoColors.borderSubtle,
                                            ),
                                            label: Text(
                                              item.$2,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: selected
                                                    ? OrixoColors.voltLime
                                                    : OrixoColors.textPrimary,
                                              ),
                                            ),
                                            onSelected: (on) {
                                              setState(() {
                                                if (on) {
                                                  _joints.add(item.$1);
                                                } else {
                                                  _joints.remove(item.$1);
                                                }
                                              });
                                            },
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),

                                OrixoBounceTap(
                                  enabled: !_saving,
                                  child: TactileVoltButton(
                                    key: const Key('profile_submit_btn'),
                                    onPressed: _saving ? null : _submit,
                                    child: _saving
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: OrixoColors.textOnVolt,
                                            ),
                                          )
                                        : Text(l10n.continueBtn),
                                  ),
                                ),
                              ],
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
        ),
      ),
    );
  }
}
