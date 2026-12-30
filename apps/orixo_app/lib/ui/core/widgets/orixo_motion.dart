import 'package:material_ui/material_ui.dart';

import '../layout/orixo_safe_insets.dart';
import '../theme/orixo_theme.dart';

/// Tactile micro-spring press wrapper using raw pointer events so it never
/// competes with inner InkWell / Button gesture arenas or double-fires taps.
class OrixoBounceTap extends StatefulWidget {
  const OrixoBounceTap({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.955,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<OrixoBounceTap> createState() => _OrixoBounceTapState();
}

class _OrixoBounceTapState extends State<OrixoBounceTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onPointerUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      onPointerCancel: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 90 : 220),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Smooth, lag-free collapsible wrapper for distraction-free focus mode.
/// Keeps layout transitions silky without abrupt frame jumps.
class OrixoFocusCollapse extends StatelessWidget {
  const OrixoFocusCollapse({
    super.key,
    required this.visible,
    required this.child,
    this.duration = const Duration(milliseconds: 280),
  });

  final bool visible;
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSize(
        duration: duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedOpacity(
          duration: Duration(milliseconds: (duration.inMilliseconds * 0.78).round()),
          curve: Curves.easeOut,
          opacity: visible ? 1.0 : 0.0,
          child: visible
              ? child
              : const SizedBox(width: double.infinity, height: 0),
        ),
      ),
    );
  }
}

/// Shared InputDecoration with top-right notched floating border label (in RTL)
/// and icon anchored cleanly on the right side (`prefixIcon`).
InputDecoration buildOrixoNotchedInputDecoration({
  required String labelText,
  String? hintText,
  TextDirection? hintTextDirection,
  required IconData rightIcon,
  bool focused = false,
  Color? iconColor,
}) {
  return InputDecoration(
    labelText: labelText,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    floatingLabelAlignment: FloatingLabelAlignment.start,
    alignLabelWithHint: true,
    labelStyle: const TextStyle(
      color: OrixoColors.textPrimary,
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
    ),
    floatingLabelStyle: const TextStyle(
      color: OrixoColors.textPrimary,
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
    ),
    hintText: hintText,
    hintTextDirection: hintTextDirection,
    hintStyle: const TextStyle(
      color: Color(0x6E94A38A),
      fontSize: 15.5,
      letterSpacing: 1.1,
    ),
    counterText: '',
    prefixIcon: Padding(
      padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
      child: OrixoIcon(
        rightIcon,
        color: iconColor ?? OrixoColors.textPrimary,
        size: 20,
      ),
    ),
    prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    filled: true,
    fillColor: const Color(0xFF0A0D08),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: OrixoColors.borderSubtle),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: OrixoColors.borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: OrixoColors.voltLime, width: 1.5),
    ),
  );
}

/// Custom notched-border wrapper that places [label] cleanly right on the top-right
/// border line (in Persian RTL), matching [buildOrixoNotchedInputDecoration] for
/// custom inputs such as our 5-digit tactile OTP tile row.
class OrixoNotchedBorderBox extends StatelessWidget {
  const OrixoNotchedBorderBox({
    super.key,
    required this.label,
    required this.focused,
    required this.child,
    this.error = false,
    this.padding = const EdgeInsets.fromLTRB(14, 18, 14, 14),
    this.backgroundColor = const Color(0xFF0A0D08),
    this.labelBackgroundColor = const Color(0xFF12160F),
  });

  final String label;
  final bool focused;
  final bool error;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color labelBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final borderColor = error
        ? const Color(0xFFFF6B6B)
        : (focused ? OrixoColors.voltLime : OrixoColors.borderSubtle);
    final labelColor = error
        ? const Color(0xFFFF6B6B)
        : OrixoColors.textPrimary;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(top: 9),
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
              width: focused || error ? 1.5 : 1.0,
            ),
            boxShadow: focused
                ? const [
                    BoxShadow(
                      color: Color(0x22C2FF0A),
                      blurRadius: 14,
                      spreadRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
        PositionedDirectional(
          top: 0,
          start: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
            decoration: BoxDecoration(
              color: labelBackgroundColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: 'ModamPro',
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: labelColor,
              ),
              child: Text(label),
            ),
          ),
        ),
      ],
    );
  }
}

/// Mixin that reliably detects keyboard dismissal across iOS Safari PWA (including
/// tapping the iOS toolbar checkmark `✓` Done key), native iOS/Android, and Web.
mixin OrixoKeyboardDismissMixin<T extends StatefulWidget>
    on State<T>, WidgetsBindingObserver {
  VoidCallback? _removeWebKbListener;
  double _lastBottomInset = 0;

  void onExternalKeyboardDismissed();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _removeWebKbListener = listenForWebKeyboardDismiss(() {
      if (mounted) onExternalKeyboardDismissed();
    });
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted) return;
    final view = View.maybeOf(context);
    if (view == null) return;
    final bottom = view.viewInsets.bottom / view.devicePixelRatio;
    if (_lastBottomInset > 100 && bottom < 40) {
      onExternalKeyboardDismissed();
    }
    _lastBottomInset = bottom;
  }

  @override
  void dispose() {
    _removeWebKbListener?.call();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Sleek tactile capsule switch inspired by the dark CRM/Admin reference:
/// - ON: Crisp Volt-Lime pill track with deep obsidian circular thumb (high contrast, never neon-on-neon)
/// - OFF: Deep carbon pill track with clean off-white circular thumb
class OrixoCapsuleSwitch extends StatelessWidget {
  const OrixoCapsuleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 50,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: value ? OrixoColors.voltLime : const Color(0xFF282C25),
          border: Border.all(
            color: value ? const Color(0x55FFFFFF) : const Color(0x22FFFFFF),
            width: 1,
          ),
          boxShadow: value
              ? const [
                  BoxShadow(
                    color: Color(0x38C2FF0A),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? const Color(0xFF0A0D07) : const Color(0xFFE6EEE0),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 4,
                  offset: Offset(0, 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
