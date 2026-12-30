import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/orixo_theme.dart';
import '../../../core/widgets/orixo_motion.dart';

/// Signature frosted-glass blur-in transition matching the CRM reference video.
class AdminGlassBlurReveal extends StatelessWidget {
  const AdminGlassBlurReveal({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 360),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, t, inner) {
        final sigma = (1.0 - t) * 7.0;
        return Opacity(
          opacity: (0.25 + 0.75 * t).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 10.0),
            child: sigma > 0.15
                ? ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: inner,
                  )
                : inner,
          ),
        );
      },
      child: child,
    );
  }
}

/// Executive Bento KPI Card (Dark Carbon OR Bright Volt-Lime Hero Variant)
/// with animated Count-Up value and top-corner circular arrow badge.
class AdminKpiCard extends StatelessWidget {
  const AdminKpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    this.isLimeHero = false,
    this.onTap,
  });

  final String title;
  final int value;
  final String subtitle;
  final IconData icon;
  final bool isLimeHero;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isLimeHero ? OrixoColors.textOnVolt : OrixoColors.textPrimary;
    final subFg =
        isLimeHero ? const Color(0xBF080B05) : OrixoColors.textMuted;

    return OrixoBounceTap(
      enabled: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: isLimeHero
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFD2FF2E), Color(0xFFB3F000)],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF171B14), Color(0xFF0C0F0A)],
                  ),
            border: Border.all(
              color: isLimeHero
                  ? const Color(0x40FFFFFF)
                  : const Color(0x18FFFFFF),
            ),
            boxShadow: [
              BoxShadow(
                color: isLimeHero
                    ? const Color(0x38C2FF0A)
                    : const Color(0xC0000000),
                offset: const Offset(0, 8),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  OrixoIcon(
                    icon,
                    size: 16,
                    color: isLimeHero
                        ? OrixoColors.textOnVolt
                        : OrixoColors.voltLime,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isLimeHero
                          ? const Color(0xFF10130D)
                          : const Color(0xFF23281F),
                    ),
                    child: Center(
                      child: OrixoIcon(
                        Icons.north_west_rounded,
                        size: 14,
                        color: isLimeHero
                            ? OrixoColors.voltLime
                            : OrixoColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value.toDouble()),
                duration: const Duration(milliseconds: 680),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  v.round().toString(),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 32,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    color: fg,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: subFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive Diagonal-Hatched Bar Chart (exact CRM video `Engagement rate` aesthetic).
class AdminHatchedBarChart extends StatefulWidget {
  const AdminHatchedBarChart({
    super.key,
    required this.title,
    required this.monthlyValues,
    required this.yearlyValues,
    required this.labels,
  });

  final String title;
  final List<double> monthlyValues;
  final List<double> yearlyValues;
  final List<String> labels;

  @override
  State<AdminHatchedBarChart> createState() => _AdminHatchedBarChartState();
}

class _AdminHatchedBarChartState extends State<AdminHatchedBarChart> {
  bool _yearly = false;
  int _selected = 3;

  @override
  Widget build(BuildContext context) {
    final values = _yearly ? widget.yearlyValues : widget.monthlyValues;
    final maxVal = values.fold<double>(1.0, (a, b) => math.max(a, b));
    final selectedIdx = _selected.clamp(0, values.length - 1);

    return TactileCarbonCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const OrixoIcon(
                Icons.bar_chart_rounded,
                size: 18,
                color: OrixoColors.voltLime,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: OrixoColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0D08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: OrixoColors.borderSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MiniTogglePill(
                      label: 'ماهانه',
                      active: !_yearly,
                      onTap: () => setState(() => _yearly = false),
                    ),
                    _MiniTogglePill(
                      label: 'سالانه',
                      active: _yearly,
                      onTap: () => setState(() => _yearly = true),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Floating Glass Tooltip Pill for Selected Bar
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Container(
                key: ValueKey('tip_${_yearly}_$selectedIdx'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xCC1E2419),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x44C2FF0A)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.labels[selectedIdx]}: ',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: OrixoColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${values[selectedIdx].round()} فعالیت',
                      style: const TextStyle(
                        fontSize: 12,
                        color: OrixoColors.voltLime,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(values.length, (i) {
                final frac = (values[i] / maxVal).clamp(0.14, 1.0);
                final active = i == selectedIdx;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selected = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.1, end: frac),
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeOutCubic,
                                builder: (context, hFrac, _) {
                                  return FractionallySizedBox(
                                    heightFactor: hFrac,
                                    widthFactor: 0.84,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: CustomPaint(
                                        painter: _DiagonalHatchedBarPainter(
                                          active: active,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: active ? 6 : 4,
                            height: active ? 6 : 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: active
                                  ? OrixoColors.voltLime
                                  : const Color(0x28FFFFFF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.labels[i],
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  active ? FontWeight.w900 : FontWeight.w600,
                              color: active
                                  ? OrixoColors.textPrimary
                                  : OrixoColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTogglePill extends StatelessWidget {
  const _MiniTogglePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: active ? OrixoColors.voltLime : Colors.transparent,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: active ? OrixoColors.textOnVolt : OrixoColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _DiagonalHatchedBarPainter extends CustomPainter {
  const _DiagonalHatchedBarPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: active
            ? const [Color(0xFF8B8EFF), Color(0xFF5659D6)]
            : const [Color(0xFF343852), Color(0xFF1F2233)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    // Subtle diagonal stripe pattern matching the CRM video bars
    final stripe = Paint()
      ..color = active ? const Color(0x36FFFFFF) : const Color(0x249FA3FF)
      ..strokeWidth = 2.0;

    for (double x = -size.height; x < size.width + size.height; x += 8.0) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }

    if (active) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, 3.5),
        Paint()..color = OrixoColors.voltLime,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DiagonalHatchedBarPainter oldDelegate) =>
      oldDelegate.active != active;
}

/// Interactive Dot-Matrix Activity Heatmap (exact CRM video `Time visit` card).
class AdminActivityHeatmap extends StatelessWidget {
  const AdminActivityHeatmap({super.key});

  static const _days = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
  static const _slots = ['۰۹', '۱۳', '۱۷', '۲۱'];
  static const _matrix = [
    [1, 2, 1, 2, 3, 2, 1],
    [2, 3, 2, 3, 4, 3, 2],
    [3, 4, 3, 4, 4, 3, 2],
    [2, 3, 4, 3, 2, 1, 1],
  ];

  Color _tileColor(int level) {
    switch (level) {
      case 4:
        return OrixoColors.voltLime;
      case 3:
        return const Color(0xFF7CB814);
      case 2:
        return const Color(0xFF395212);
      default:
        return const Color(0xFF1A1F16);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TactileCarbonCard(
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
                    Icons.schedule_rounded,
                    size: 18,
                    color: OrixoColors.voltLime,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'ساعات اوج فعالیت',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: OrixoColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [1, 2, 3, 4].map((lvl) {
                  return Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: _tileColor(lvl),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(_slots.length, (r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      _slots[r],
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: OrixoColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ...List.generate(_days.length, (c) {
                    final lvl = _matrix[r][c];
                    return Expanded(
                      child: Container(
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: _tileColor(lvl),
                          borderRadius: BorderRadius.circular(7),
                          border: lvl == 4
                              ? Border.all(
                                  color: const Color(0x66FFFFFF),
                                  width: 0.8,
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 24),
              ..._days.map(
                (d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: OrixoColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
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

/// Diagonal-Hatched Thick Capsule Slider (exact match to CRM Settings sliders).
class AdminHatchedSlider extends StatelessWidget {
  const AdminHatchedSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final frac = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        void handleOffset(Offset localPos) {
          final isRtl = Directionality.of(context) == TextDirection.rtl;
          final raw = (localPos.dx / width).clamp(0.0, 1.0);
          final normalized = isRtl ? (1.0 - raw) : raw;
          onChanged(min + normalized * (max - min));
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => handleOffset(d.localPosition),
          onHorizontalDragUpdate: (d) => handleOffset(d.localPosition),
          child: SizedBox(
            height: 30,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(
                size: Size(width, 30),
                painter: _HatchedSliderPainter(
                  fraction: frac,
                  isRtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HatchedSliderPainter extends CustomPainter {
  const _HatchedSliderPainter({
    required this.fraction,
    required this.isRtl,
  });

  final double fraction;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    canvas.drawRect(full, Paint()..color = const Color(0xFF1F241B));

    final fillW = (size.width * fraction).clamp(14.0, size.width);
    final fillRect = isRtl
        ? Rect.fromLTWH(size.width - fillW, 0, fillW, size.height)
        : Rect.fromLTWH(0, 0, fillW, size.height);

    canvas.save();
    canvas.clipRect(fillRect);
    canvas.drawRect(
      fillRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7B7EF8), Color(0xFF5D60E2)],
        ).createShader(fillRect),
    );
    final stripe = Paint()
      ..color = const Color(0x33FFFFFF)
      ..strokeWidth = 2.0;
    for (double x = -size.height; x < size.width + size.height; x += 8.0) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
    canvas.restore();

    // Crisp vertical silver-white capsule handle
    final handleX = isRtl
        ? (size.width - fillW + 5.0).clamp(8.0, size.width - 8.0)
        : (fillW - 5.0).clamp(8.0, size.width - 8.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(handleX, size.height / 2),
          width: 7,
          height: 22,
        ),
        const Radius.circular(999),
      ),
      Paint()..color = const Color(0xFFF6FAF0),
    );
  }

  @override
  bool shouldRepaint(covariant _HatchedSliderPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.isRtl != isRtl;
}
