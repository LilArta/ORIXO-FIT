import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/widgets/orixo_motion.dart';
import 'widgets/orixo_floating_navbar.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _tabIndex = 0;
  String? _swappedPushExercise;

  void _openQuickActionSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: OrixoColors.carbonTop,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: OrixoColors.borderSubtle,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const Text(
              'اقدام سریع',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: OrixoColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'تمرین باشگاهی، مأموریت خانگی یا جایگزینی حرکت را فوری شروع کنید:',
              style: TextStyle(fontSize: 12.5, color: OrixoColors.textMuted),
            ),
            const SizedBox(height: 16),
            _QuickActionTile(
              icon: Icons.fitness_center_rounded,
              title: 'شروع تمرین باشگاهی',
              subtitle: 'کاتالوگ ۶۸۴ حرکت 3D و برنامه‌ساز (فاز ۱)',
              onTap: () {
                Navigator.of(ctx).pop();
                setState(() => _tabIndex = 1);
              },
            ),
            const SizedBox(height: 10),
            _QuickActionTile(
              icon: Icons.bolt_rounded,
              title: 'مأموریت روزانه سولو لولینگ',
              subtitle: 'شمارش هوشمند تکرار با دوربین گوشی (فاز ۲)',
              onTap: () {
                Navigator.of(ctx).pop();
                setState(() => _tabIndex = 2);
              },
            ),
            const SizedBox(height: 10),
            _QuickActionTile(
              icon: Icons.swap_horiz_rounded,
              title: 'جایگزینی سریع حرکت (Smart Swap)',
              subtitle: 'جایگزینی تک‌لمسی ایمن برای مفاصل حساس',
              onTap: () {
                Navigator.of(ctx).pop();
                _openSwapSheet(context);
              },
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _openSwapSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final reasons = [
      (
        l10n.jointWrist,
        'پرس سینه دستگاه (بدون فشار روی مچ)',
      ),
      (
        l10n.jointArm,
        'پرس دمبل دست خنثی (فشار کم روی آرنج)',
      ),
      (
        l10n.jointShoulder,
        'فلای دستگاه نشسته (ایمن برای شانه)',
      ),
      (
        l10n.jointKnee,
        'اسکوات تا صندلی (Box Squat ایمن)',
      ),
      (
        l10n.jointBack,
        'پلانک دست صاف (حمایت از کمر)',
      ),
      (
        l10n.swapReasonTooHard,
        'شنا با زانو روی زمین (Knee Push-Ups)',
      ),
      (
        l10n.swapReasonNoEquip,
        'شنا شیب‌دار (بدون نیاز به دستگاه)',
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: OrixoColors.carbonTop,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final safe = OrixoSafeMetrics.of(context);

    final navItems = [
      OrixoNavTabItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: l10n.navHome,
        keyName: 'nav_tab_home',
      ),
      OrixoNavTabItem(
        icon: Icons.fitness_center_outlined,
        activeIcon: Icons.fitness_center_rounded,
        label: l10n.navGym,
        keyName: 'nav_tab_gym',
      ),
      OrixoNavTabItem(
        icon: Icons.bolt_outlined,
        activeIcon: Icons.bolt_rounded,
        label: l10n.navQuests,
        keyName: 'nav_tab_quests',
      ),
      OrixoNavTabItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: l10n.navProfile,
        keyName: 'nav_tab_profile',
      ),
    ];

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final user = widget.controller.user;
        final defaultPush = (user?.canDoStandardPushups ?? false)
            ? 'شنای سوئدی استاندارد (Push-Up)'
            : 'شنا شیب‌دار / زانو (سطح ایمن)';
        final activePushName = _swappedPushExercise ?? defaultPush;
        const activeCardioName = 'اسکوات تا صندلی (Box Squat)';

        Widget body;
        if (_tabIndex == 0) {
          body = ListView(
            key: const ValueKey('dash_tab_0'),
            padding: EdgeInsets.fromLTRB(
              20,
              safe.top + 10,
              20,
              safe.bottom + 116,
            ),
            children: [
              // Top Header (cleanly below Dynamic Island blur)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        key: const Key('owner_admin_secret_trigger'),
                        onLongPress: () => context.go('/admin'),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: OrixoColors.carbonTop,
                            border: Border.all(
                                color: OrixoColors.voltLime, width: 2),
                          ),
                          child: const Center(
                            child: Text(
                              'OX',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: OrixoColors.voltLime,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dashboardGreeting(user?.effectiveName ?? 'شکارچی'),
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
                ],
              ),
              const SizedBox(height: 20),

              // Volt-Lime Hero Banner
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
                        Expanded(
                          child: Text(
                            l10n.dailyQuestTitle,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: OrixoColors.voltLime,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OrixoBounceTap(
                          child: TactilePillButton(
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _QuestProgressRow(
                        title: activePushName, progress: 0.75, label: '15 / 20'),
                    const SizedBox(height: 12),
                    const _QuestProgressRow(
                        title: activeCardioName, progress: 0.60, label: '9 / 15'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Weekly Volume Bars Card
              TactileCarbonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'آمادگی هفته (پیش‌نمایش فاز ۱)',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: OrixoColors.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          '684 3D',
                          textDirection: TextDirection.ltr,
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
            key: const ValueKey('dash_tab_1'),
            icon: Icons.fitness_center_rounded,
            title: l10n.navGym,
            subtitle: l10n.phase1ComingSoon,
          );
        } else if (_tabIndex == 2) {
          body = _PhasePlaceholder(
            key: const ValueKey('dash_tab_2'),
            icon: Icons.camera_enhance_rounded,
            title: l10n.navQuests,
            subtitle: l10n.phase2ComingSoon,
          );
        } else {
          body = ListView(
            key: const ValueKey('dash_tab_3'),
            padding: EdgeInsets.fromLTRB(
              20,
              safe.top + 14,
              20,
              safe.bottom + 116,
            ),
            children: [
              TactileCarbonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.effectiveName ?? 'شکارچی',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user?.phoneE164 ?? user?.email ?? '',
                      textDirection: TextDirection.ltr,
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
                          _StatChip(
                              label: '${user!.weightKg!.toStringAsFixed(0)} kg'),
                        if (user?.bmi != null)
                          _StatChip(
                              label:
                                  l10n.bmiReadout(user!.bmi!.toStringAsFixed(1))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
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

        return Scaffold(
          extendBody: true,
          body: CalorieRaysBackground(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.985, end: 1.0)
                              .animate(anim),
                          child: child,
                        ),
                      ),
                      child: body,
                    ),
                  ),
                ),

                // Floating Two-Piece Bottom Navbar (low sleek anchor above home indicator)
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: (safe.bottom > 16.0 ? safe.bottom - 10.0 : 8.0)
                      .clamp(8.0, 16.0),
                  child: Center(
                    child: OrixoFloatingNavbar(
                      items: navItems,
                      selectedIndex: _tabIndex,
                      onSelect: (i) => setState(() => _tabIndex = i),
                      onCenterFabTap: () => _openQuickActionSheet(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OrixoBounceTap(
      child: TactileCarbonCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        borderRadius: 18,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0x22C2FF0A),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: OrixoIcon(icon, color: OrixoColors.voltLime, size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: OrixoColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const OrixoArrowIcon(
              isForward: true,
              color: OrixoColors.textMuted,
              size: 16,
              strokeWidth: 2.5,
            ),
          ],
        ),
      ),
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
              textDirection: TextDirection.ltr,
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

class _PhasePlaceholder extends StatelessWidget {
  const _PhasePlaceholder({
    super.key,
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
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 108),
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
