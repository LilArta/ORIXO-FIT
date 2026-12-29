import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _tabIndex = 0;
  String? _swappedPushExercise;

  void _openSwapSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isFa = widget.controller.isPersian;

    final reasons = [
      (
        l10n.jointWrist,
        isFa ? 'پرس سینه دستگاه (بدون فشار روی مچ)' : 'Chest Press Machine (Neutral Wrist)',
      ),
      (
        l10n.jointArm,
        isFa ? 'پرس دمبل دست خنثی (فشار کم روی آرنج)' : 'Neutral-Grip Dumbbell Press',
      ),
      (
        l10n.jointShoulder,
        isFa ? 'فلای دستگاه نشسته (ایمن برای شانه)' : 'Seated Pec Deck Fly',
      ),
      (
        l10n.jointKnee,
        isFa ? 'اسکوات تا صندلی (Box Squat ایمن)' : 'Bodyweight Box Squat (Zero Impact)',
      ),
      (
        l10n.jointBack,
        isFa ? 'پلانک دست صاف (حمایت از کمر)' : 'Hand Plank (Lumbar Safe)',
      ),
      (
        l10n.swapReasonTooHard,
        isFa ? 'شنا با زانو روی زمین (Knee Push-Ups)' : 'Bodyweight Knee Push-Ups (Tier 2)',
      ),
      (
        l10n.swapReasonNoEquip,
        isFa ? 'شنا شیب‌دار (بدون نیاز به دستگاه)' : 'Incline Push-Up (Zero Equipment)',
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: OrixoColors.carbonTop,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.swapSheetTitle,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: OrixoColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.swapSheetSub,
              style: const TextStyle(fontSize: 12.5, color: OrixoColors.textMuted),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: reasons.map((r) {
                return TactilePillButton(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onPressed: () {
                    setState(() => _swappedPushExercise = r.$2);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: OrixoColors.voltLime,
                        content: Text(
                          l10n.swappedSuccess(r.$2),
                          style: const TextStyle(
                            color: OrixoColors.textOnVolt,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    r.$1,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final user = widget.controller.user;
        final isFa = widget.controller.isPersian;
        final defaultPush = (user?.canDoStandardPushups ?? false)
            ? (isFa ? 'شنای سوئدی استاندارد (Push-Up)' : 'Standard Push-Up')
            : (isFa ? 'شنا شیب‌دار / زانو (سطح ایمن)' : 'Incline / Knee Push-Up');
        final activePushName = _swappedPushExercise ?? defaultPush;
        final activeCardioName = (user?.canDoJumping ?? true)
            ? (isFa ? 'برپی (Burpees)' : 'Burpees')
            : (isFa ? 'اسکوات تا صندلی (بدون پرش)' : 'Box Squat (Low Impact)');

        Widget body;
        if (_tabIndex == 0) {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              // Top Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: OrixoColors.carbonTop,
                          border: Border.all(color: OrixoColors.voltLime, width: 2),
                        ),
                        child: const Center(
                          child: Text(
                            'OX',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: OrixoColors.voltLime,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dashboardGreeting(user?.effectiveName ?? 'Hunter'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: OrixoColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x26C2FF0A),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.hunterRankBadge(user?.hunterRank ?? 'E'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: OrixoColors.voltLime,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TactilePillButton(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: () =>
                        widget.controller.setLanguage(isFa ? 'en' : 'fa'),
                    child: Text(
                      isFa ? 'EN' : 'FA',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: OrixoColors.voltLime,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Volt-Lime Hero Banner (Exact Reference Slot)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [OrixoColors.voltLimeLight, OrixoColors.voltLimeDeep],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x99000000),
                      offset: Offset(6, 8),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.activePlanTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: OrixoColors.textOnVolt,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.activePlanSub,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xCC080B05),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0x24000000),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: OrixoIcon(
                          Icons.fitness_center_rounded,
                          color: OrixoColors.textOnVolt,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Solo Leveling Daily Quest Card with Working 1-Tap Swap
              TactileCarbonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.dailyQuestTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: OrixoColors.voltLime,
                          ),
                        ),
                        TactilePillButton(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          onPressed: () => _openSwapSheet(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const OrixoIcon(
                                Icons.swap_horiz_rounded,
                                size: 16,
                                color: OrixoColors.voltLime,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.swapExerciseBtn,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: OrixoColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _QuestProgressRow(title: activePushName, progress: 0.75, label: '15 / 20'),
                    const SizedBox(height: 12),
                    _QuestProgressRow(title: activeCardioName, progress: 0.60, label: '9 / 15'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Weekly Volume Bars Card (Calorie/Stats Aesthetic)
              TactileCarbonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isFa ? 'آمادگی هفته (پیش‌نمایش فاز ۱)' : 'Weekly Volume (Phase 1 Ready)',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: OrixoColors.textSecondary,
                          ),
                        ),
                        const Text(
                          '684 3D',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: OrixoColors.voltLime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 86,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [0.55, 0.88, 0.35, 0.62, 0.74, 0.96, 0.78]
                            .asMap()
                            .entries
                            .map((entry) {
                          final highlight = entry.key == 1 || entry.key == 5;
                          return Container(
                            width: 18,
                            height: 80 * entry.value,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: highlight
                                  ? OrixoColors.voltLime
                                  : const Color(0x667CB814),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        } else if (_tabIndex == 1) {
          body = _PhasePlaceholder(
            icon: Icons.fitness_center_rounded,
            title: l10n.navGym,
            subtitle: l10n.phase1ComingSoon,
          );
        } else if (_tabIndex == 2) {
          body = _PhasePlaceholder(
            icon: Icons.camera_enhance_rounded,
            title: l10n.navQuests,
            subtitle: l10n.phase2ComingSoon,
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            children: [
              TactileCarbonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.effectiveName ?? 'Hunter',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user?.phoneE164 ?? user?.email ?? '',
                      style: const TextStyle(color: OrixoColors.textMuted),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (user?.gender != null)
                          _StatChip(
                            label: user!.gender == 'male'
                                ? l10n.maleLabel
                                : l10n.femaleLabel,
                          ),
                        if (user?.weightKg != null)
                          _StatChip(label: '${user!.weightKg!.toStringAsFixed(0)} kg'),
                        if (user?.bmi != null)
                          _StatChip(label: l10n.bmiReadout(user!.bmi!.toStringAsFixed(1))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TactileCarbonCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.languageSettingLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TactilePillButton(
                      height: 38,
                      selected: true,
                      onPressed: () =>
                          widget.controller.setLanguage(isFa ? 'en' : 'fa'),
                      child: Text(
                        isFa ? 'فارسی → English' : 'English → فارسی',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: OrixoColors.voltLime,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TactilePillButton(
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
            ],
          );
        }

        return Scaffold(
          body: CalorieRaysBackground(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: body,
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: TactileCarbonCard(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    borderRadius: 999,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _NavIconBtn(
                          icon: Icons.home_rounded,
                          label: l10n.navHome,
                          selected: _tabIndex == 0,
                          onTap: () => setState(() => _tabIndex = 0),
                        ),
                        _NavIconBtn(
                          icon: Icons.fitness_center_rounded,
                          label: l10n.navGym,
                          selected: _tabIndex == 1,
                          onTap: () => setState(() => _tabIndex = 1),
                        ),
                        _NavIconBtn(
                          icon: Icons.bolt_rounded,
                          label: l10n.navQuests,
                          selected: _tabIndex == 2,
                          onTap: () => setState(() => _tabIndex = 2),
                        ),
                        _NavIconBtn(
                          icon: Icons.person_rounded,
                          label: l10n.navProfile,
                          selected: _tabIndex == 3,
                          onTap: () => setState(() => _tabIndex = 3),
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
    );
  }
}

class _QuestProgressRow extends StatelessWidget {
  const _QuestProgressRow({
    required this.title,
    required this.progress,
    required this.label,
  });

  final String title;
  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: OrixoColors.voltLime,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: const Color(0x1FFFFFFF),
            valueColor: const AlwaysStoppedAnimation(OrixoColors.voltLime),
          ),
        ),
      ],
    );
  }
}

class _NavIconBtn extends StatelessWidget {
  const _NavIconBtn({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected ? OrixoColors.voltLime : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OrixoIcon(
              icon,
              size: 20,
              color: selected ? OrixoColors.textOnVolt : OrixoColors.textMuted,
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: OrixoColors.textOnVolt,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhasePlaceholder extends StatelessWidget {
  const _PhasePlaceholder({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: TactileCarbonCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OrixoIcon(icon, size: 52, color: OrixoColors.voltLime),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: OrixoColors.textMuted, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x1EC2FF0A),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: OrixoColors.borderLimeSoft),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: OrixoColors.voltLime,
        ),
      ),
    );
  }
}
