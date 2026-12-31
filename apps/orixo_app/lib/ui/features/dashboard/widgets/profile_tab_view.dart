import 'dart:convert';
import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/user_profile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/layout/orixo_safe_insets.dart';
import '../../../core/state/app_controller.dart';
import '../../../core/theme/orixo_theme.dart';
import '../../../core/widgets/orixo_motion.dart';

/// Advanced Pro Profile Tab:
/// 1) Identity Card with real gallery Avatar Photo Picker (256x256 JPEG compressed), Rank/XP & Mini Stats
/// 2) Body & Joint Health (Height/Weight/Level, visual BMI spectrum bar, Capabilities & Joint Chips — NO log-weight button)
/// 3) Offline 3D Asset Cache Manager (Gender rig switch, 684-exercise pack download progress & clear cache)
/// 4) Workout & App Preferences (Rest timer presets, Barbell weight, Notifications, Haptic, Persian voice)
/// 5) Events & Live Challenges (Interactive join/reminder pills)
/// 6) Clean Logout CTA
class ProfileTabView extends StatefulWidget {
  const ProfileTabView({
    super.key,
    required this.controller,
    required this.safe,
  });

  final OrixoAppController controller;
  final OrixoSafeMetrics safe;

  @override
  State<ProfileTabView> createState() => _ProfileTabViewState();
}

class _ProfileTabViewState extends State<ProfileTabView> {
  Future<void> _handleAvatarTap(BuildContext context) async {
    final hasPhoto = widget.controller.currentAvatarBase64 != null;
    if (!hasPhoto) {
      await _pickNewPhoto();
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF10130D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: OrixoColors.borderSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const Text(
                'تصویر پروفایل',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: OrixoColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TactileVoltButton(
                height: 48,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await _pickNewPhoto();
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OrixoIcon(
                      Icons.photo_library_rounded,
                      size: 18,
                      color: OrixoColors.textOnVolt,
                    ),
                    SizedBox(width: 8),
                    Text('انتخاب عکس جدید از گالری'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TactilePillButton(
                height: 46,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await widget.controller.setAvatarBase64(null);
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OrixoIcon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Color(0xFFFF6B6B),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'حذف تصویر فعلی',
                      style: TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickNewPhoto() async {
    final base64Img = await pickAvatarPhotoBase64();
    if (base64Img != null && base64Img.isNotEmpty) {
      await widget.controller.setAvatarBase64(base64Img);
    }
  }

  void _openEditIdentitySheet(BuildContext context, OrixoUser? user) {
    final nameCtrl = TextEditingController(text: user?.displayName ?? '');
    double heightCm = (user?.heightCm ?? 178).toDouble().clamp(135.0, 220.0);
    double weightKg = (user?.weightKg ?? 80.0).clamp(40.0, 180.0);
    String level = user?.fitnessLevel ?? 'beginner';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF10130D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: OrixoColors.borderSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const Text(
                    'ویرایش اطلاعات پروفایل',
                    style: TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w900,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: buildOrixoNotchedInputDecoration(
                      labelText: 'نام نمایشی',
                      rightIcon: Icons.badge_outlined,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'قد: ${heightCm.round()} سانتی‌متر',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Slider(
                    value: heightCm,
                    min: 135,
                    max: 220,
                    activeColor: OrixoColors.voltLime,
                    onChanged: (v) => setSheetState(() => heightCm = v),
                  ),
                  Text(
                    'وزن: ${weightKg.round()} کیلوگرم',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Slider(
                    value: weightKg,
                    min: 40,
                    max: 180,
                    activeColor: OrixoColors.voltLime,
                    onChanged: (v) => setSheetState(() => weightKg = v),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ('beginner', 'مبتدی'),
                      ('intermediate', 'متوسط'),
                      ('advanced', 'حرفه‌ای'),
                    ].map((item) {
                      final active = level == item.$1;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: TactilePillButton(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            selected: active,
                            onPressed: () =>
                                setSheetState(() => level = item.$1),
                            child: Text(
                              item.$2,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: active
                                    ? OrixoColors.voltLime
                                    : OrixoColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  TactileVoltButton(
                    height: 50,
                    onPressed: () async {
                      await widget.controller.updateUserCapabilities(
                        displayName: nameCtrl.text.trim().isEmpty
                            ? user?.effectiveName
                            : nameCtrl.text.trim(),
                        heightCm: heightCm.round(),
                        weightKg: double.parse(weightKg.toStringAsFixed(1)),
                        fitnessLevel: level,
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('ذخیره تغییرات'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _levelLabel(String level) {
    switch (level) {
      case 'intermediate':
        return 'متوسط';
      case 'advanced':
        return 'حرفه‌ای';
      default:
        return 'مبتدی';
    }
  }

  (String, Color) _bmiCategory(double bmi) {
    if (bmi < 18.5) return ('کم‌وزن', const Color(0xFF38BDF8));
    if (bmi < 25.0) return ('متعادل', OrixoColors.voltLime);
    if (bmi < 30.0) return ('اضافه‌وزن', const Color(0xFFFBBF24));
    return ('بالا', const Color(0xFFFF6B6B));
  }

  Uint8List? _decodeAvatar(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = widget.controller.user;
    final prefs = widget.controller.workoutPrefs;
    final avatarBytes = _decodeAvatar(widget.controller.currentAvatarBase64);

    final bmi = user?.bmi ?? 25.0;
    final bmiMeta = _bmiCategory(bmi);
    final bmiFrac = ((bmi - 15.0) / (36.0 - 15.0)).clamp(0.04, 0.96);

    final xp = user?.xp ?? 0;
    const xpTarget = 500;
    final xpFrac = (xp / xpTarget).clamp(0.0, 1.0);
    final streakDays = user?.streakDays ?? 0;
    final prCount = user?.prCount ?? 0;
    final adherence = user?.adherencePercent ?? 0;

    final gender = user?.gender ?? widget.controller.selectedGender;
    final packPct = widget.controller.fullPackDownloadPercent;
    final cachedMb = (packPct / 100.0 * 104.0).clamp(0.0, 104.0);

    final jointOptions = [
      ('wrist', l10n.jointWrist),
      ('elbow_arm', l10n.jointArm),
      ('shoulder', l10n.jointShoulder),
      ('knee', l10n.jointKnee),
      ('ankle', l10n.jointAnkle),
      ('lower_back', l10n.jointBack),
    ];
    final activeJoints = user?.jointSensitivities.toSet() ?? <String>{};

    return ListView(
      key: const ValueKey('profile_tab_listview'),
      padding: EdgeInsets.fromLTRB(
        20,
        widget.safe.top + 12,
        20,
        widget.safe.bottom + 114,
      ),
      children: [
        // 1. HERO IDENTITY CARD (Avatar Photo Picker + Rank/XP + Mini Stats)
        TactileCarbonCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  // Tappable Avatar with Photo Picker Badge
                  GestureDetector(
                    key: const Key('profile_avatar_picker_btn'),
                    onTap: () => _handleAvatarTap(context),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          padding: const EdgeInsets.all(2.5),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                OrixoColors.voltLimeLight,
                                OrixoColors.voltLimeDeep,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x44C2FF0A),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: avatarBytes != null
                                ? Image.memory(
                                    avatarBytes,
                                    fit: BoxFit.cover,
                                    width: 67,
                                    height: 67,
                                  )
                                : Container(
                                    color: const Color(0xFF0E120B),
                                    child: Center(
                                      child: Text(
                                        (user?.effectiveName ?? 'OX')
                                            .characters
                                            .take(2)
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: OrixoColors.voltLime,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: -2,
                          end: -2,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: OrixoColors.voltLime,
                              border: Border.all(
                                color: const Color(0xFF0A0D08),
                                width: 2,
                              ),
                            ),
                            child: const Center(
                              child: OrixoIcon(
                                Icons.camera_alt_rounded,
                                size: 13,
                                color: OrixoColors.textOnVolt,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                user?.effectiveName ?? 'شکارچی',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                  color: OrixoColors.textPrimary,
                                ),
                              ),
                            ),
                            OrixoBounceTap(
                              child: GestureDetector(
                                key: const Key('profile_edit_btn'),
                                onTap: () =>
                                    _openEditIdentitySheet(context, user),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A0D08),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: OrixoColors.borderSubtle,
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      OrixoIcon(
                                        Icons.edit_rounded,
                                        size: 13,
                                        color: OrixoColors.voltLime,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'ویرایش',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: OrixoColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.phoneE164 ?? '',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 12,
                            color: OrixoColors.textMuted,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x28C2FF0A),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: OrixoColors.borderLimeSoft,
                                ),
                              ),
                              child: Text(
                                'RANK ${user?.hunterRank ?? "E"}',
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  color: OrixoColors.voltLime,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'عضو ORIXO-FIT',
                              style: TextStyle(
                                fontSize: 11,
                                color: OrixoColors.textMuted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // XP Rank Progress Track
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'پیشرفت تا رنک بعدی',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: OrixoColors.textSecondary,
                    ),
                  ),
                  Text(
                    '$xp / $xpTarget XP',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: OrixoColors.voltLime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: xpFrac,
                  minHeight: 7,
                  backgroundColor: const Color(0x1EFFFFFF),
                  valueColor:
                      const AlwaysStoppedAnimation(OrixoColors.voltLime),
                ),
              ),
              const SizedBox(height: 16),

              // 3 Mini Bento Stats (real user metrics — 0 for brand-new accounts)
              Row(
                children: [
                  Expanded(
                    child: _MiniStatTile(
                      value: '$streakDays',
                      label: 'روز متوالی',
                      accent: streakDays > 0
                          ? OrixoColors.voltLime
                          : OrixoColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniStatTile(
                      value: prCount > 0 ? '+$prCount PR' : '0 PR',
                      label: 'رکورد جدید',
                      accent: prCount > 0
                          ? const Color(0xFF7B7EF8)
                          : OrixoColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniStatTile(
                      value: '$adherence%',
                      label: 'پایبندی',
                      accent: adherence > 0
                          ? OrixoColors.textPrimary
                          : OrixoColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. BODY & JOINT HEALTH CARD (NO "ثبت وزن امروز" button here!)
        TactileCarbonCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionHeader(
                icon: Icons.monitor_heart_outlined,
                title: 'وضعیت بدنی و مفاصل',
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _BodyMetricBox(
                      label: 'قد',
                      value: '${user?.heightCm ?? 178} cm',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BodyMetricBox(
                      label: 'وزن',
                      value: '${(user?.weightKg ?? 80).toStringAsFixed(0)} kg',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BodyMetricBox(
                      label: 'سطح',
                      value: _levelLabel(user?.fitnessLevel ?? 'beginner'),
                      isPersianValue: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Visual BMI Spectrum Gauge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'شاخص BMI: ${bmi.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: bmiMeta.$2.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      bmiMeta.$1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: bmiMeta.$2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final markerX =
                      (constraints.maxWidth * bmiFrac).clamp(6.0, constraints.maxWidth - 6.0);
                  return SizedBox(
                    height: 16,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF38BDF8),
                                OrixoColors.voltLime,
                                Color(0xFFFBBF24),
                                Color(0xFFFF6B6B),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: markerX - 6,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFF0A0D08),
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x99000000),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const Divider(color: OrixoColors.borderSubtle, height: 24),

              // Capabilities Switches
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.canJumpQuestion,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: OrixoColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OrixoCapsuleSwitch(
                    value: user?.canDoJumping ?? true,
                    onChanged: (v) =>
                        widget.controller.updateUserCapabilities(canDoJumping: v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.canPushupQuestion,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: OrixoColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OrixoCapsuleSwitch(
                    value: user?.canDoStandardPushups ?? false,
                    onChanged: (v) => widget.controller
                        .updateUserCapabilities(canDoStandardPushups: v),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'مفاصل حساس (برای جایگزین‌ساز ایمن)',
                style: TextStyle(
                  fontSize: 11.5,
                  color: OrixoColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: jointOptions.map((item) {
                  final selected = activeJoints.contains(item.$1);
                  return FilterChip(
                    selected: selected,
                    selectedColor: const Color(0x33C2FF0A),
                    checkmarkColor: OrixoColors.voltLime,
                    backgroundColor: const Color(0xFF0A0D08),
                    side: BorderSide(
                      color: selected
                          ? OrixoColors.voltLime
                          : OrixoColors.borderSubtle,
                    ),
                    label: Text(
                      item.$2,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: selected
                            ? OrixoColors.voltLime
                            : OrixoColors.textPrimary,
                      ),
                    ),
                    onSelected: (on) {
                      final next = Set<String>.from(activeJoints);
                      if (on) {
                        next.add(item.$1);
                      } else {
                        next.remove(item.$1);
                      }
                      widget.controller.updateUserCapabilities(
                        jointSensitivities: next.toList(),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. OFFLINE 3D CACHE MANAGER CARD
        TactileCarbonCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionHeader(
                icon: Icons.cloud_done_outlined,
                title: 'مدیریت حافظه آفلاین 3D',
              ),
              const SizedBox(height: 12),

              // Gender 3D Rig Switcher
              Row(
                children: [
                  Expanded(
                    child: TactilePillButton(
                      height: 40,
                      selected: gender == 'male',
                      onPressed: () => widget.controller.setGender('male'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OrixoIcon(
                            Icons.male_rounded,
                            size: 17,
                            color: gender == 'male'
                                ? OrixoColors.voltLime
                                : OrixoColors.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'مدل 3D مرد',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: gender == 'male'
                                  ? OrixoColors.voltLime
                                  : OrixoColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TactilePillButton(
                      height: 40,
                      selected: gender == 'female',
                      onPressed: () => widget.controller.setGender('female'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OrixoIcon(
                            Icons.female_rounded,
                            size: 17,
                            color: gender == 'female'
                                ? OrixoColors.voltLime
                                : OrixoColors.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'مدل 3D زن',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: gender == 'female'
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
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.controller.isFullOfflinePackDownloaded
                          ? 'کل ۶۸۴ حرکت آفلاین آماده است'
                          : widget.controller.isDownloadingFullPack
                              ? 'در حال دانلود پک ۶۸۴ حرکت...'
                              : packPct == 0
                                  ? 'حافظه آفلاین خالی است'
                                  : 'پک پایه آفلاین آماده است',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: OrixoColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${cachedMb.toStringAsFixed(1)} / 104 MB',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: packPct == 0
                          ? OrixoColors.textMuted
                          : OrixoColors.voltLime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (packPct / 100.0).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: const Color(0x1EFFFFFF),
                  valueColor:
                      const AlwaysStoppedAnimation(OrixoColors.voltLime),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: OrixoBounceTap(
                      enabled: !widget.controller.isFullOfflinePackDownloaded &&
                          !widget.controller.isDownloadingFullPack,
                      child: TactileVoltButton(
                        key: const Key('profile_download_offline_btn'),
                        height: 44,
                        borderRadius: 999,
                        onPressed:
                            (widget.controller.isFullOfflinePackDownloaded ||
                                    widget.controller.isDownloadingFullPack)
                                ? null
                                : () => widget.controller
                                    .startDownloadFullOfflinePack(),
                        child: Text(
                          widget.controller.isFullOfflinePackDownloaded
                              ? '۶۸۴ حرکت کش شد ✓'
                              : widget.controller.isDownloadingFullPack
                                  ? 'در حال دانلود ($packPct%)'
                                  : 'دانلود کل ۶۸۴ حرکت',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TactilePillButton(
                      key: const Key('profile_clear_cache_btn'),
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      onPressed: (packPct == 0 &&
                              !widget.controller.isDownloadingFullPack)
                          ? null
                          : () async {
                              await widget.controller.clearOffline3DCache();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: OrixoColors.carbonTop,
                                    content: Text(
                                      'حافظه کش مدل 3D با موفقیت پاک‌سازی شد (0.0 MB)',
                                      style: TextStyle(
                                        color: OrixoColors.voltLime,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                      child: Text(
                        packPct == 0 ? 'کش خالی است' : 'پاک‌سازی کش',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: packPct == 0
                              ? OrixoColors.textMuted
                              : OrixoColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. WORKOUT & APP PREFERENCES CARD
        TactileCarbonCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionHeader(
                icon: Icons.tune_rounded,
                title: 'تنظیمات تمرین و اپلیکیشن',
              ),
              const SizedBox(height: 14),

              // Rest Timer Presets
              const Text(
                'تایمر استراحت پیش‌فرض بین ست‌ها',
                style: TextStyle(
                  fontSize: 12,
                  color: OrixoColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [30, 60, 90, 120].map((sec) {
                  final active = prefs.defaultRestSeconds == sec;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: TactilePillButton(
                        height: 38,
                        padding: EdgeInsets.zero,
                        selected: active,
                        onPressed: () => widget.controller.updateWorkoutPrefs(
                          prefs.copyWith(defaultRestSeconds: sec),
                        ),
                        child: Text(
                          '${sec}s',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: active
                                ? OrixoColors.voltLime
                                : OrixoColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Default Barbell Weight
              const Text(
                'وزن میله هالتر پیش‌فرض (محاسبه‌گر صفحه)',
                style: TextStyle(
                  fontSize: 12,
                  color: OrixoColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [15, 20].map((kg) {
                  final active = prefs.barbellWeightKg == kg;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: TactilePillButton(
                        height: 38,
                        selected: active,
                        onPressed: () => widget.controller.updateWorkoutPrefs(
                          prefs.copyWith(barbellWeightKg: kg),
                        ),
                        child: Text(
                          '$kg kg',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: active
                                ? OrixoColors.voltLime
                                : OrixoColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Divider(color: OrixoColors.borderSubtle, height: 24),

              _PrefSwitchRow(
                label: 'اعلان پایان استراحت و نام حرکت بعدی',
                value: prefs.restNotifications,
                onChanged: (v) => widget.controller.updateWorkoutPrefs(
                  prefs.copyWith(restNotifications: v),
                ),
              ),
              const SizedBox(height: 12),
              _PrefSwitchRow(
                label: 'بازخورد لرزشی لمسی (Haptic)',
                value: prefs.hapticFeedback,
                onChanged: (v) => widget.controller.updateWorkoutPrefs(
                  prefs.copyWith(hapticFeedback: v),
                ),
              ),
              const SizedBox(height: 12),
              _PrefSwitchRow(
                label: 'شمارش صوتی فارسی هنگام تمرین',
                value: prefs.persianVoiceCount,
                onChanged: (v) => widget.controller.updateWorkoutPrefs(
                  prefs.copyWith(persianVoiceCount: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 5. EVENTS & LIVE CHALLENGES SECTION
        TactileCarbonCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionHeader(
                icon: Icons.celebration_rounded,
                title: 'رویدادها و چالش‌ها (Events)',
              ),
              const SizedBox(height: 14),
              _EventCardTile(
                id: 'event_streak_30',
                badge: 'LIVE',
                badgeColor: OrixoColors.voltLime,
                title: 'چالش ۳۰ روزه بدون توقف',
                subtitle: '۲۴۸ ورزشکار فعال • ۱۲ روز باقی‌مانده',
                joined: widget.controller.joinedEvents
                    .contains('event_streak_30'),
                joinLabel: 'شرکت در رویداد',
                joinedLabel: 'عضو شدید ✓',
                onToggle: () =>
                    widget.controller.toggleEventJoined('event_streak_30'),
              ),
              const SizedBox(height: 10),
              _EventCardTile(
                id: 'event_pushup_500',
                badge: 'هفتگی',
                badgeColor: const Color(0xFF7B7EF8),
                title: 'چالش ۵۰۰ شنا در هفته',
                subtitle: 'جایزه: +250 XP و ارتقای سریع رنک',
                joined: widget.controller.joinedEvents
                    .contains('event_pushup_500'),
                joinLabel: 'شروع چالش',
                joinedLabel: 'در حال انجام ✓',
                onToggle: () =>
                    widget.controller.toggleEventJoined('event_pushup_500'),
              ),
              const SizedBox(height: 10),
              _EventCardTile(
                id: 'event_monthly_rank',
                badge: 'به‌زودی',
                badgeColor: OrixoColors.textSecondary,
                title: 'مسابقه رنک ماهانه اوریکسوفیت',
                subtitle: 'رقابت شکارچیان • شروع اول ماه آینده',
                joined: widget.controller.joinedEvents
                    .contains('event_monthly_rank'),
                joinLabel: 'یادآوری کن',
                joinedLabel: 'یادآوری روشن ✓',
                onToggle: () =>
                    widget.controller.toggleEventJoined('event_monthly_rank'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 6. CLEAN LOGOUT BUTTON
        OrixoBounceTap(
          child: TactilePillButton(
            height: 50,
            onPressed: () async {
              await widget.controller.logout();
              if (context.mounted) context.go('/auth');
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const OrixoIcon(
                  Icons.logout_rounded,
                  size: 18,
                  color: Color(0xFFFF6B6B),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.logoutBtn,
                  style: const TextStyle(
                    color: Color(0xFFFF6B6B),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OrixoIcon(icon, size: 19, color: OrixoColors.voltLime),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: OrixoColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStatTile extends StatelessWidget {
  const _MiniStatTile({
    required this.value,
    required this.label,
    required this.accent,
  });

  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0D08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OrixoColors.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: OrixoColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyMetricBox extends StatelessWidget {
  const _BodyMetricBox({
    required this.label,
    required this.value,
    this.isPersianValue = false,
  });

  final String label;
  final String value;
  final bool isPersianValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0D08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OrixoColors.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: OrixoColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textDirection:
                isPersianValue ? TextDirection.rtl : TextDirection.ltr,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: OrixoColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrefSwitchRow extends StatelessWidget {
  const _PrefSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: OrixoColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        OrixoCapsuleSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _EventCardTile extends StatelessWidget {
  const _EventCardTile({
    required this.id,
    required this.badge,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
    required this.joined,
    required this.joinLabel,
    required this.joinedLabel,
    required this.onToggle,
  });

  final String id;
  final String badge;
  final Color badgeColor;
  final String title;
  final String subtitle;
  final bool joined;
  final String joinLabel;
  final String joinedLabel;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0D08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: joined ? const Color(0x55C2FF0A) : OrixoColors.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: badgeColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: OrixoColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: OrixoColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                key: Key('event_toggle_$id'),
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: joined
                        ? const Color(0x28C2FF0A)
                        : OrixoColors.voltLime,
                    border: joined
                        ? Border.all(color: OrixoColors.borderLimeSoft)
                        : null,
                  ),
                  child: Text(
                    joined ? joinedLabel : joinLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: joined
                          ? OrixoColors.voltLime
                          : OrixoColors.textOnVolt,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
