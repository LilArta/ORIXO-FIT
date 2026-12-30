import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/user_profile.dart';
import '../../core/layout/orixo_safe_insets.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/orixo_theme.dart';
import '../../core/utils/orixo_numerals.dart';
import '../../core/widgets/orixo_motion.dart';
import 'widgets/admin_crm_widgets.dart';

/// Dedicated Owner Admin Panel (`/admin`) — CRM/Admin Glass + Tactile Carbon 3D:
/// - Exclusive owner controls separated completely from regular user profiles.
/// - Responsive widescreen desktop & compact mobile layout (`LayoutBuilder`).
/// - 4 Tabs with frosted-glass blur-in transitions:
///   0) نمای کلی (Overview KPIs, Hatched Chart, Heatmap, System Events)
///   1) کاربران (Full User CRUD: Add, Role/RBAC, Reset Onboarding, Ban/Unban, Delete)
///   2) آنالیتیکس (Multi-metric analytics & recent activity deltas)
///   3) تنظیمات (Live OTP anti-spam toggle/slider, Mock SMS toggle, Registration lock, Reset)
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key, required this.controller});

  final OrixoAppController controller;

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  int _tabIndex = 0;
  String _searchQuery = '';
  String _roleFilter = 'all'; // all | admin | coach | athlete | banned
  int _analyticsMetric = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.refreshAdminData();
  }

  static const _tabs = [
    (label: 'نمای کلی', icon: Icons.dashboard_rounded, key: 'admin_tab_overview'),
    (label: 'کاربران', icon: Icons.people_alt_rounded, key: 'admin_tab_users'),
    (label: 'آنالیتیکس', icon: Icons.insights_rounded, key: 'admin_tab_analytics'),
    (label: 'تنظیمات', icon: Icons.tune_rounded, key: 'admin_tab_settings'),
  ];

  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'ادمین';
      case 'coach':
        return 'مربی';
      default:
        return 'ورزشکار';
    }
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'admin':
        return OrixoColors.voltLime;
      case 'coach':
        return const Color(0xFF7B7EF8);
      default:
        return OrixoColors.textSecondary;
    }
  }

  void _openAddUserSheet(BuildContext context) {
    final phoneCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    String selectedRole = 'athlete';
    String selectedGender = 'male';
    bool completed = true;
    String? err;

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
              padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: OrixoColors.borderSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const Text(
                    'افزودن کاربر جدید',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('admin_add_phone_field'),
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    maxLength: 11,
                    decoration: buildOrixoNotchedInputDecoration(
                      labelText: 'شماره موبایل',
                      hintText: '09123456789',
                      hintTextDirection: TextDirection.ltr,
                      rightIcon: Icons.phone_iphone_rounded,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('admin_add_name_field'),
                    controller: nameCtrl,
                    decoration: buildOrixoNotchedInputDecoration(
                      labelText: 'نام نمایشی',
                      hintText: 'مثلاً علی رضایی',
                      rightIcon: Icons.badge_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'سطح دسترسی (نقش)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: OrixoColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ('athlete', 'ورزشکار'),
                      ('coach', 'مربی'),
                      ('admin', 'ادمین'),
                    ].map((r) {
                      final active = selectedRole == r.$1;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: TactilePillButton(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            selected: active,
                            onPressed: () =>
                                setSheetState(() => selectedRole = r.$1),
                            child: Text(
                              r.$2,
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
                  Row(
                    children: [
                      Expanded(
                        child: TactilePillButton(
                          height: 42,
                          selected: selectedGender == 'male',
                          onPressed: () =>
                              setSheetState(() => selectedGender = 'male'),
                          child: Text(
                            'مرد',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: selectedGender == 'male'
                                  ? OrixoColors.voltLime
                                  : OrixoColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TactilePillButton(
                          height: 42,
                          selected: selectedGender == 'female',
                          onPressed: () =>
                              setSheetState(() => selectedGender = 'female'),
                          child: Text(
                            'زن',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: selectedGender == 'female'
                                  ? OrixoColors.voltLime
                                  : OrixoColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'پروفایل اولیه تکمیل‌شده باشد',
                          style: TextStyle(
                            fontSize: 13,
                            color: OrixoColors.textPrimary,
                          ),
                        ),
                      ),
                      OrixoCapsuleSwitch(
                        value: completed,
                        onChanged: (v) => setSheetState(() => completed = v),
                      ),
                    ],
                  ),
                  if (err != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      err!,
                      style: const TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  TactileVoltButton(
                    key: const Key('admin_add_submit_btn'),
                    onPressed: () async {
                      final digits = OrixoNumerals.toLatin(phoneCtrl.text)
                          .replaceAll(RegExp(r'[^0-9]'), '');
                      if (digits.length != 11 || !digits.startsWith('09')) {
                        setSheetState(() =>
                            err = 'شماره موبایل باید ۱۱ رقم و با 09 شروع شود.');
                        return;
                      }
                      await widget.controller.adminAddUser(
                        phone: digits,
                        displayName: nameCtrl.text,
                        role: selectedRole,
                        gender: selectedGender,
                        onboardingCompleted: completed,
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('ایجاد کاربر'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openUserActionsSheet(BuildContext context, OrixoUser target) {
    final phoneKey = target.phoneE164 ?? '';
    final isBanned = widget.controller.isPhoneBanned(phoneKey);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF10130D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: OrixoColors.borderSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Text(
                'مدیریت دسترسی: ${target.effectiveName}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: OrixoColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                phoneKey,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 13,
                  color: OrixoColors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'تغییر نقش کاربر',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: OrixoColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ('athlete', 'ورزشکار'),
                  ('coach', 'مربی'),
                  ('admin', 'ادمین'),
                ].map((r) {
                  final active = target.role == r.$1;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: TactilePillButton(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        selected: active,
                        onPressed: () async {
                          await widget.controller
                              .adminUpdateUserRole(phoneKey, r.$1);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                        child: Text(
                          r.$2,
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
              TactilePillButton(
                key: Key('admin_reset_profile_$phoneKey'),
                height: 46,
                onPressed: () async {
                  await widget.controller.adminResetUserOnboarding(phoneKey);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: OrixoColors.voltLime,
                        content: Text(
                          'فرم پروفایل ریست شد — صفحه ساخت پروفایل به‌صورت زنده برای کاربر باز شد.',
                          style: TextStyle(
                            color: OrixoColors.textOnVolt,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    );
                  }
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OrixoIcon(Icons.restart_alt_rounded,
                        size: 18, color: OrixoColors.voltLime),
                    SizedBox(width: 8),
                    Text(
                      'ریست فرم پروفایل (ویرایش زنده پروفایل)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: OrixoColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TactilePillButton(
                key: Key('admin_suspend_user_$phoneKey'),
                height: 46,
                onPressed: () async {
                  await widget.controller.adminToggleBanUser(phoneKey);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: isBanned
                            ? OrixoColors.voltLime
                            : const Color(0xFFFF5C5C),
                        content: Text(
                          isBanned
                              ? 'مسدودیت شماره برداشته شد — دسترسی کاربر زنده باز شد.'
                              : 'شماره مسدود (Suspend) شد — دسترسی کاربر به وب‌سایت فوراً قطع شد.',
                          style: TextStyle(
                            color: isBanned
                                ? OrixoColors.textOnVolt
                                : Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    );
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OrixoIcon(
                      isBanned ? Icons.lock_open_rounded : Icons.block_rounded,
                      size: 18,
                      color: isBanned
                          ? OrixoColors.voltLime
                          : const Color(0xFFFFB020),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isBanned
                          ? 'رفع مسدودیت این شماره'
                          : 'مسدود کردن ورود این شماره',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: isBanned
                            ? OrixoColors.voltLime
                            : const Color(0xFFFFB020),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: const Color(0x22FF4D4D),
                  border: Border.all(color: const Color(0x66FF6B6B)),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    key: Key('admin_delete_user_$phoneKey'),
                    borderRadius: BorderRadius.circular(999),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await _confirmDeleteUser(context, target);
                    },
                    child: const SizedBox(
                      height: 46,
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OrixoIcon(
                              Icons.delete_forever_rounded,
                              size: 18,
                              color: Color(0xFFFF6B6B),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'حذف دائمی این کاربر',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFF6B6B),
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

  Future<void> _confirmDeleteUser(BuildContext context, OrixoUser target) async {
    final phoneKey = target.phoneE164 ?? '';
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xBA000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: TactileCarbonCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'حذف کاربر ${target.effectiveName}؟',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: OrixoColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'اکانت شماره $phoneKey و تمام اطلاعات پروفایلش کامل پاک می‌شود تا در صورت ورود مجدد از صفر ثبت‌نام کند.',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: OrixoColors.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TactilePillButton(
                      height: 44,
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text(
                        'انصراف',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: OrixoColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF5C5C), Color(0xFFD93636)],
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          key: const Key('admin_confirm_delete_btn'),
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => Navigator.of(ctx).pop(true),
                          child: const SizedBox(
                            height: 44,
                            child: Center(
                              child: Text(
                                'بله، حذف شود',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      await widget.controller.adminDeleteUser(phoneKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final safe = OrixoSafeMetrics.of(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final users = widget.controller.adminUsers;
        final cfg = widget.controller.adminConfig;

        return Scaffold(
          backgroundColor: OrixoColors.bgObsidian,
          body: CalorieRaysBackground(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 860;
                return Column(
                  children: [
                    // Floating CRM Glass Top Navbar
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 28 : 14,
                        safe.top + 8,
                        isWide ? 28 : 14,
                        10,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xD911150E),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0x1EFFFFFF)),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xA6000000),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: const LinearGradient(
                                          colors: [
                                            OrixoColors.voltLimeLight,
                                            OrixoColors.voltLimeDeep,
                                          ],
                                        ),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'OX',
                                          textDirection: TextDirection.ltr,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                            color: OrixoColors.textOnVolt,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'پنل مدیریت اوریکسوفیت',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w900,
                                              color: OrixoColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            'OWNER CONSOLE',
                                            textDirection: TextDirection.ltr,
                                            style: TextStyle(
                                              fontSize: 10,
                                              letterSpacing: 1.2,
                                              fontWeight: FontWeight.w800,
                                              color: OrixoColors.voltLime,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isWide) ...[
                                      _buildNavPills(),
                                      const SizedBox(width: 10),
                                    ],
                                    OrixoBounceTap(
                                      child: TactilePillButton(
                                        key: const Key('admin_refresh_btn'),
                                        height: 36,
                                        width: 36,
                                        padding: EdgeInsets.zero,
                                        onPressed: () =>
                                            widget.controller.refreshAdminData(),
                                        child: const OrixoIcon(
                                          Icons.refresh_rounded,
                                          size: 16,
                                          color: OrixoColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    OrixoBounceTap(
                                      child: TactilePillButton(
                                        key: const Key('admin_exit_btn'),
                                        height: 36,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        onPressed: () {
                                          if (widget.controller.isAuthenticated) {
                                            context.go('/dashboard');
                                          } else {
                                            context.go('/auth');
                                          }
                                        },
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            OrixoIcon(
                                              Icons.open_in_new_rounded,
                                              size: 14,
                                              color: OrixoColors.voltLime,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'ورود به اپ',
                                              style: TextStyle(
                                                fontSize: 11.5,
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
                                if (!isWide) ...[
                                  const SizedBox(height: 10),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: _buildNavPills(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Tab Body with Frosted-Glass Blur-In Transition
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          isWide ? 28 : 16,
                          8,
                          isWide ? 28 : 16,
                          safe.bottom + 28,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1180),
                            child: AdminGlassBlurReveal(
                              key: ValueKey('admin_body_$_tabIndex'),
                              child: _tabIndex == 0
                                  ? _buildOverviewTab(users, cfg, isWide)
                                  : _tabIndex == 1
                                      ? _buildUsersTab(users, isWide)
                                      : _tabIndex == 2
                                          ? _buildAnalyticsTab(users, isWide)
                                          : _buildSettingsTab(cfg, isWide),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavPills() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_tabs.length, (i) {
        final tab = _tabs[i];
        final active = _tabIndex == i;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.5),
          child: GestureDetector(
            key: Key(tab.key),
            onTap: () => setState(() => _tabIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: active ? OrixoColors.voltLime : Colors.transparent,
                border: active
                    ? null
                    : Border.all(color: const Color(0x16FFFFFF)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OrixoIcon(
                    tab.icon,
                    size: 14,
                    color: active
                        ? OrixoColors.textOnVolt
                        : OrixoColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    tab.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: active
                          ? OrixoColors.textOnVolt
                          : OrixoColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildOverviewTab(
    List<OrixoUser> users,
    AdminSystemConfig cfg,
    bool isWide,
  ) {
    final onboardedCount = users.where((u) => u.onboardingCompleted).length;
    final bannedCount = widget.controller.bannedPhones.length;
    final activeCount = (users.length - bannedCount).clamp(0, 999999);

    final kpiCards = [
      AdminKpiCard(
        title: 'کل کاربران',
        value: users.length,
        subtitle: '$onboardedCount پروفایل تکمیل‌شده',
        icon: Icons.group_rounded,
        onTap: () => setState(() => _tabIndex = 1),
      ),
      AdminKpiCard(
        title: 'مربیان و ادمین‌ها',
        value: users.where((u) => u.role != 'athlete').length,
        subtitle: '$bannedCount شماره مسدودشده',
        icon: Icons.verified_user_rounded,
        onTap: () => setState(() => _tabIndex = 1),
      ),
      AdminKpiCard(
        title: 'اکانت‌های فعال',
        value: activeCount,
        subtitle: cfg.enforceOtpCooldown
            ? 'ضداسپم پیامک فعال (${cfg.otpCooldownSeconds}s)'
            : 'حالت تست سریع (کول‌داون خاموش)',
        icon: Icons.bolt_rounded,
        isLimeHero: true,
        onTap: () => setState(() => _tabIndex = 3),
      ),
    ];

    final eventsCard = TactileCarbonCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  OrixoIcon(
                    Icons.notifications_active_rounded,
                    size: 18,
                    color: OrixoColors.voltLime,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'رویدادها و کاربران اخیر',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _openAddUserSheet(context),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: OrixoColors.voltLime,
                  ),
                  child: const Center(
                    child: OrixoIcon(
                      Icons.add_rounded,
                      size: 18,
                      color: OrixoColors.textOnVolt,
                      bold: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (users.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'هنوز کاربری ثبت نشده است. با دکمه + کاربر تست اضافه کنید یا از صفحه ورود ثبت‌نام کنید.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: OrixoColors.textMuted,
                  height: 1.5,
                ),
              ),
            )
          else
            ...users.take(4).map((u) {
              final initials = u.effectiveName.characters.take(2).toString();
              final banned = widget.controller.isPhoneBanned(u.phoneE164 ?? '');
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => _openUserActionsSheet(context, u),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0D08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: OrixoColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: banned
                                ? const Color(0x33FF5C5C)
                                : const Color(0x28C2FF0A),
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: banned
                                    ? const Color(0xFFFF6B6B)
                                    : OrixoColors.voltLime,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                u.effectiveName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: OrixoColors.textPrimary,
                                ),
                              ),
                              Text(
                                u.phoneE164 ?? '',
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: OrixoColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0x1EFFFFFF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            banned ? 'مسدود' : _roleLabel(u.role),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: banned
                                  ? const Color(0xFFFF6B6B)
                                  : _roleColor(u.role),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Welcome Header
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'خوش آمدید، مدیر سیستم',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'کنترل کامل کاربران، نقش‌ها، ضداسپم پیامک و وضعیت اپلیکیشن',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: OrixoColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF5D60E2),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'OWNER',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // KPI Row (3-column on desktop, stacked cleanly on mobile)
        if (isWide)
          Row(
            children: [
              Expanded(child: kpiCards[0]),
              const SizedBox(width: 14),
              Expanded(child: kpiCards[1]),
              const SizedBox(width: 14),
              Expanded(child: kpiCards[2]),
            ],
          )
        else ...[
          kpiCards[2],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: kpiCards[0]),
              const SizedBox(width: 12),
              Expanded(child: kpiCards[1]),
            ],
          ),
        ],
        const SizedBox(height: 16),

        // Charts + Heatmap + Events Grid
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                flex: 5,
                child: AdminHatchedBarChart(
                  title: 'نرخ ورود و تعامل',
                  monthlyValues: [18, 34, 28, 56, 44, 62],
                  yearlyValues: [120, 210, 185, 340, 290, 410],
                  labels: ['فر', 'ار', 'خر', 'تی', 'مر', 'شه'],
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(flex: 4, child: AdminActivityHeatmap()),
              const SizedBox(width: 14),
              Expanded(flex: 4, child: eventsCard),
            ],
          )
        else ...[
          const AdminHatchedBarChart(
            title: 'نرخ ورود و تعامل',
            monthlyValues: [18, 34, 28, 56, 44, 62],
            yearlyValues: [120, 210, 185, 340, 290, 410],
            labels: ['فر', 'ار', 'خر', 'تی', 'مر', 'شه'],
          ),
          const SizedBox(height: 14),
          const AdminActivityHeatmap(),
          const SizedBox(height: 14),
          eventsCard,
        ],
      ],
    );
  }

  Widget _buildUsersTab(List<OrixoUser> users, bool isWide) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = users.where((u) {
      final phone = (u.phoneE164 ?? '').toLowerCase();
      final name = u.effectiveName.toLowerCase();
      final banned = widget.controller.isPhoneBanned(u.phoneE164 ?? '');
      if (q.isNotEmpty && !phone.contains(q) && !name.contains(q)) {
        return false;
      }
      if (_roleFilter == 'banned') return banned;
      if (_roleFilter != 'all' && u.role != _roleFilter) return false;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مدیریت کاربران و دسترسی‌ها',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${users.length} کاربر ثبت‌شده — افزودن، تغییر نقش، مسدودیت و حذف دائمی',
                    style: const TextStyle(
                      fontSize: 12,
                      color: OrixoColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            OrixoBounceTap(
              child: TactileVoltButton(
                key: const Key('admin_add_user_btn'),
                height: 44,
                borderRadius: 999,
                onPressed: () => _openAddUserSheet(context),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OrixoIcon(
                      Icons.add_rounded,
                      size: 18,
                      color: OrixoColors.textOnVolt,
                      bold: true,
                    ),
                    SizedBox(width: 4),
                    Text('کاربر جدید', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Search & Filter Bar
        TactileCarbonCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: buildOrixoNotchedInputDecoration(
                  labelText: 'جستجو',
                  hintText: 'نام یا شماره موبایل...',
                  rightIcon: Icons.search_rounded,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ('all', 'همه (${users.length})'),
                    ('admin', 'ادمین'),
                    ('coach', 'مربی'),
                    ('athlete', 'ورزشکار'),
                    ('banned', 'مسدود (${widget.controller.bannedPhones.length})'),
                  ].map((f) {
                    final active = _roleFilter == f.$1;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _roleFilter = f.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: active
                                ? OrixoColors.voltLime
                                : const Color(0xFF0A0D08),
                            border: Border.all(
                              color: active
                                  ? OrixoColors.voltLime
                                  : OrixoColors.borderSubtle,
                            ),
                          ),
                          child: Text(
                            f.$2,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: active
                                  ? OrixoColors.textOnVolt
                                  : OrixoColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // User List
        if (filtered.isEmpty)
          const TactileCarbonCard(
            padding: EdgeInsets.all(28),
            child: Center(
              child: Text(
                'کاربری با این مشخصات پیدا نشد.',
                style: TextStyle(color: OrixoColors.textMuted),
              ),
            ),
          )
        else
          ...filtered.map((u) {
            final phone = u.phoneE164 ?? '';
            final banned = widget.controller.isPhoneBanned(phone);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TactileCarbonCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 20,
                onTap: () => _openUserActionsSheet(context, u),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: banned
                            ? const Color(0x28FF5C5C)
                            : const Color(0x22C2FF0A),
                        border: Border.all(
                          color: banned
                              ? const Color(0x88FF6B6B)
                              : const Color(0x44C2FF0A),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          u.effectiveName.characters.take(2).toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: banned
                                ? const Color(0xFFFF6B6B)
                                : OrixoColors.voltLime,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  u.effectiveName,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w900,
                                    color: OrixoColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: banned
                                      ? const Color(0x2EFF5C5C)
                                      : const Color(0x1EFFFFFF),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  banned ? 'مسدود' : _roleLabel(u.role),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: banned
                                        ? const Color(0xFFFF6B6B)
                                        : _roleColor(u.role),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$phone  •  ${u.onboardingCompleted ? "پروفایل کامل" : "در انتظار پروفایل"}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: OrixoColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: Key('admin_user_menu_$phone'),
                      onPressed: () => _openUserActionsSheet(context, u),
                      icon: const OrixoIcon(
                        Icons.more_vert_rounded,
                        color: OrixoColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildAnalyticsTab(List<OrixoUser> users, bool isWide) {
    const metrics = [
      (
        label: 'ورودها',
        total: '1,420',
        delta: '+18.4%',
        monthly: [22.0, 38.0, 31.0, 64.0, 52.0, 74.0],
        yearly: [210.0, 320.0, 290.0, 480.0, 410.0, 590.0],
      ),
      (
        label: 'تکمیل پروفایل',
        total: '94.2%',
        delta: '+6.1%',
        monthly: [68.0, 74.0, 80.0, 88.0, 91.0, 94.0],
        yearly: [60.0, 72.0, 79.0, 86.0, 90.0, 94.0],
      ),
      (
        label: 'کاربران جدید',
        total: '312',
        delta: '+24.0%',
        monthly: [12.0, 19.0, 25.0, 42.0, 38.0, 58.0],
        yearly: [90.0, 140.0, 175.0, 260.0, 240.0, 312.0],
      ),
    ];

    final cur = metrics[_analyticsMetric];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'آنالیتیکس و عملکرد پلتفرم',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: OrixoColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(metrics.length, (i) {
              final active = _analyticsMetric == i;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _analyticsMetric = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: active
                          ? OrixoColors.voltLime
                          : const Color(0xFF141811),
                      border: Border.all(
                        color: active
                            ? OrixoColors.voltLime
                            : OrixoColors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      metrics[i].label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: active
                            ? OrixoColors.textOnVolt
                            : OrixoColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),
        AdminHatchedBarChart(
          title: '${cur.label} (${cur.total} • ${cur.delta})',
          monthlyValues: cur.monthly,
          yearlyValues: cur.yearly,
          labels: const ['فر', 'ار', 'خر', 'تی', 'مر', 'شه'],
        ),
        const SizedBox(height: 14),
        const AdminActivityHeatmap(),
      ],
    );
  }

  Widget _buildSettingsTab(AdminSystemConfig cfg, bool isWide) {
    final cooldownCard = TactileCarbonCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              OrixoIcon(Icons.shield_outlined,
                  size: 18, color: OrixoColors.voltLime),
              SizedBox(width: 8),
              Text(
                'زمان کول‌داون پیامک (ضداسپم)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: OrixoColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${cfg.otpCooldownSeconds}s',
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: OrixoColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          AdminHatchedSlider(
            value: cfg.otpCooldownSeconds.toDouble(),
            min: 30,
            max: 180,
            onChanged: (v) {
              widget.controller.adminUpdateConfig(
                cfg.copyWith(otpCooldownSeconds: (v / 10).round() * 10),
              );
            },
          ),
          const SizedBox(height: 10),
          const Text(
            'فاصله اجباری بین هر دو درخواست کد تایید هنگام روشن بودن ضداسپم.',
            style: TextStyle(fontSize: 11.5, color: OrixoColors.textMuted),
          ),
        ],
      ),
    );

    final attemptsCard = TactileCarbonCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              OrixoIcon(Icons.password_rounded,
                  size: 18, color: OrixoColors.voltLime),
              SizedBox(width: 8),
              Text(
                'سقف تلاش مجاز ورود کد ۵ رقمی',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: OrixoColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${cfg.maxOtpAttempts}x',
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: OrixoColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          AdminHatchedSlider(
            value: cfg.maxOtpAttempts.toDouble(),
            min: 3,
            max: 10,
            onChanged: (v) {
              widget.controller.adminUpdateConfig(
                cfg.copyWith(maxOtpAttempts: v.round()),
              );
            },
          ),
          const SizedBox(height: 10),
          const Text(
            'پس از این تعداد ورود اشتباه، کد فعلی باطل می‌شود.',
            style: TextStyle(fontSize: 11.5, color: OrixoColors.textMuted),
          ),
        ],
      ),
    );

    final switchesCard = TactileCarbonCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'کنترل‌های زنده سیستم و دسترسی‌ها',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: OrixoColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          _AdminToggleRow(
            icon: Icons.timer_outlined,
            title: 'محدودیت ضداسپم ارسال مجدد OTP',
            subtitle: 'برای جلوگیری از اسپم پنل پیامک روشن بگذارید',
            value: cfg.enforceOtpCooldown,
            onChanged: (v) => widget.controller
                .adminUpdateConfig(cfg.copyWith(enforceOtpCooldown: v)),
          ),
          const Divider(color: OrixoColors.borderSubtle, height: 22),
          _AdminToggleRow(
            icon: Icons.sms_outlined,
            title: 'نمایش بنر پیامک آزمایشی (Mock SMS)',
            subtitle: 'در محیط تست کد ۵ رقمی بالای صفحه نمایش داده شود',
            value: cfg.mockSmsBannerEnabled,
            onChanged: (v) => widget.controller
                .adminUpdateConfig(cfg.copyWith(mockSmsBannerEnabled: v)),
          ),
          const Divider(color: OrixoColors.borderSubtle, height: 22),
          _AdminToggleRow(
            icon: Icons.person_add_alt_1_outlined,
            title: 'ثبت‌نام کاربران جدید باز باشد',
            subtitle: 'در صورت خاموشی فقط شماره‌های ثبت‌شده اجازه ورود دارند',
            value: cfg.registrationOpen,
            onChanged: (v) => widget.controller
                .adminUpdateConfig(cfg.copyWith(registrationOpen: v)),
          ),
          const Divider(color: OrixoColors.borderSubtle, height: 22),
          _AdminToggleRow(
            icon: Icons.engineering_outlined,
            title: 'حالت تعمیر و نگهداری (Maintenance)',
            subtitle: 'نمایش وضعیت تعمیر برای کاربران عادی',
            value: cfg.maintenanceMode,
            onChanged: (v) => widget.controller
                .adminUpdateConfig(cfg.copyWith(maintenanceMode: v)),
          ),
        ],
      ),
    );

    final dangerCard = TactileCarbonCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'بازنشانی کامل داده‌های تست لوکال',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: OrixoColors.textPrimary,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'پاک‌سازی همه کاربران لوکال و بازگشت تنظیمات به حالت اولیه',
                  style: TextStyle(fontSize: 11.5, color: OrixoColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TactilePillButton(
            key: const Key('admin_reset_all_btn'),
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onPressed: () async {
              await widget.controller.adminResetAllLocalData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: OrixoColors.voltLime,
                    content: Text(
                      'همه داده‌های لوکال بازنشانی شدند.',
                      style: TextStyle(
                        color: OrixoColors.textOnVolt,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              }
            },
            child: const Text(
              'ریست کامل',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFF6B6B),
              ),
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'تنظیمات و امنیت سیستم',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: OrixoColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        if (isWide)
          Row(
            children: [
              Expanded(child: cooldownCard),
              const SizedBox(width: 14),
              Expanded(child: attemptsCard),
            ],
          )
        else ...[
          cooldownCard,
          const SizedBox(height: 12),
          attemptsCard,
        ],
        const SizedBox(height: 14),
        switchesCard,
        const SizedBox(height: 14),
        dangerCard,
      ],
    );
  }
}

class _AdminToggleRow extends StatelessWidget {
  const _AdminToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0D08),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: OrixoColors.borderSubtle),
          ),
          child: Center(
            child: OrixoIcon(icon, size: 18, color: OrixoColors.voltLime),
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
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: OrixoColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: OrixoColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        OrixoCapsuleSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}
