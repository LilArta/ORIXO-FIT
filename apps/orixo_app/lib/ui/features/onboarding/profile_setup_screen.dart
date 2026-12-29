import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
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
    _gender = widget.controller.selectedGender;
    final existingName = widget.controller.user?.displayName;
    if (existingName != null && existingName.isNotEmpty) {
      _nameCtrl.text = existingName;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  double get _bmi {
    final hm = _heightCm / 100.0;
    return _weightKg / (hm * hm);
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await widget.controller.setGender(_gender);
      await widget.controller.completeOnboarding(
        displayName: _nameCtrl.text.trim().isEmpty
            ? (widget.controller.isPersian ? 'شکارچی' : 'Hunter')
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
        context.go('/awakening');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final jointOptions = [
      ('wrist', l10n.jointWrist),
      ('elbow_arm', l10n.jointArm),
      ('shoulder', l10n.jointShoulder),
      ('knee', l10n.jointKnee),
      ('ankle', l10n.jointAnkle),
      ('lower_back', l10n.jointBack),
    ];

    return Scaffold(
      body: CalorieRaysBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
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

                    // Display Name & Gender (3D Rig Selection)
                    TactileCarbonCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.displayNameLabel,
                              prefixIcon: const OrixoIcon(
                                Icons.badge_outlined,
                                color: OrixoColors.voltLime,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: TactilePillButton(
                                  selected: _gender == 'male',
                                  onPressed: () => setState(() => _gender = 'male'),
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
                                          fontWeight: FontWeight.w800,
                                          color: _gender == 'male'
                                              ? OrixoColors.voltLime
                                              : OrixoColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TactilePillButton(
                                  selected: _gender == 'female',
                                  onPressed: () => setState(() => _gender = 'female'),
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
                                          fontWeight: FontWeight.w800,
                                          color: _gender == 'female'
                                              ? OrixoColors.voltLime
                                              : OrixoColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Height, Weight & Live BMI
                    TactileCarbonCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${l10n.heightLabel}: ${_heightCm.round()}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x26C2FF0A),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: OrixoColors.borderLimeSoft),
                                ),
                                child: Text(
                                  l10n.bmiReadout(_bmi.toStringAsFixed(1)),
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
                            onChanged: (v) => setState(() => _heightCm = v),
                          ),
                          Text(
                            '${l10n.weightLabel}: ${_weightKg.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Slider(
                            value: _weightKg,
                            min: 40,
                            max: 180,
                            activeColor: OrixoColors.voltLime,
                            onChanged: (v) => setState(() => _weightKg = v),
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
                              ('intermediate', l10n.levelIntermediate),
                              ('advanced', l10n.levelAdvanced),
                            ].map((item) {
                              final selected = _fitnessLevel == item.$1;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: TactilePillButton(
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    selected: selected,
                                    onPressed: () =>
                                        setState(() => _fitnessLevel = item.$1),
                                    child: Text(
                                      item.$2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? OrixoColors.voltLime
                                            : OrixoColors.textPrimary,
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

                    // Capabilities (No forced weight bans!) + Joint Sensitivities
                    TactileCarbonCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.capabilitiesHeading,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: OrixoColors.voltLime,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: OrixoColors.voltLime,
                            title: Text(
                              l10n.canJumpQuestion,
                              style: const TextStyle(fontSize: 13),
                            ),
                            value: _canDoJumping,
                            onChanged: (v) => setState(() => _canDoJumping = v),
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: OrixoColors.voltLime,
                            title: Text(
                              l10n.canPushupQuestion,
                              style: const TextStyle(fontSize: 13),
                            ),
                            value: _canDoStandardPushups,
                            onChanged: (v) =>
                                setState(() => _canDoStandardPushups = v),
                          ),
                          const Divider(color: OrixoColors.borderSubtle),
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
                              final selected = _joints.contains(item.$1);
                              return FilterChip(
                                selected: selected,
                                selectedColor: const Color(0x33C2FF0A),
                                checkmarkColor: OrixoColors.voltLime,
                                backgroundColor: OrixoColors.carbonBottom,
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

                    TactileVoltButton(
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
