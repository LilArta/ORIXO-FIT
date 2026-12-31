import 'package:material_ui/material_ui.dart';

import '../theme/orixo_theme.dart';

/// Native vector renderer for the official ORIXO-FIT **Oryx Apex** brandmark.
///
/// Built from the exact `256x256` geometric master paths (zero text, zero bitmap
/// blur, crisp at every DPR from 16 px favicon to 512 px splash).
class OrixoBrandMark extends StatelessWidget {
  const OrixoBrandMark({
    super.key,
    this.size = 28,
    this.color = OrixoColors.voltLime,
    this.useSmallCut = false,
  });

  final double size;
  final Color color;

  /// Uses the optically airier small-size cut for badges <= 24 px.
  final bool useSmallCut;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _OryxApexPainter(
          color: color,
          useSmallCut: useSmallCut || size <= 22,
        ),
      ),
    );
  }
}

class _OryxApexPainter extends CustomPainter {
  const _OryxApexPainter({
    required this.color,
    required this.useSmallCut,
  });

  final Color color;
  final bool useSmallCut;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 256.0;
    final sy = size.height / 256.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    if (useSmallCut) {
      // Optically widened negative-space cut for crisp small-badge rendering
      final leftHorn = Path()
        ..moveTo(112, 234)
        ..cubicTo(52, 198, 20, 148, 26, 88)
        ..cubicTo(30, 56, 42, 34, 60, 20)
        ..cubicTo(60, 66, 68, 112, 92, 146)
        ..cubicTo(99, 155, 106, 164, 112, 172)
        ..close();

      final rightHorn = Path()
        ..moveTo(144, 234)
        ..cubicTo(204, 198, 236, 148, 230, 88)
        ..cubicTo(226, 56, 214, 34, 196, 20)
        ..cubicTo(196, 66, 188, 112, 164, 146)
        ..cubicTo(157, 155, 150, 164, 144, 172)
        ..close();

      final core = Path()
        ..moveTo(128, 34)
        ..lineTo(164, 70)
        ..lineTo(128, 120)
        ..lineTo(92, 70)
        ..close();

      canvas.drawPath(leftHorn, paint);
      canvas.drawPath(rightHorn, paint);
      canvas.drawPath(core, paint);
    } else {
      // Primary master geometry (matches docs/brand/logo/orixo-symbol-volt.svg)
      final leftHorn = Path()
        ..moveTo(115, 234)
        ..cubicTo(55, 198, 22, 148, 28, 88)
        ..cubicTo(32, 56, 44, 34, 62, 20)
        ..cubicTo(62, 66, 70, 112, 96, 146)
        ..cubicTo(103, 155, 109, 164, 115, 172)
        ..close();

      final rightHorn = Path()
        ..moveTo(141, 234)
        ..cubicTo(201, 198, 234, 148, 228, 88)
        ..cubicTo(224, 56, 212, 34, 194, 20)
        ..cubicTo(194, 66, 186, 112, 160, 146)
        ..cubicTo(153, 155, 147, 164, 141, 172)
        ..close();

      final core = Path()
        ..moveTo(128, 36)
        ..lineTo(166, 74)
        ..lineTo(128, 126)
        ..lineTo(90, 74)
        ..close();

      canvas.drawPath(leftHorn, paint);
      canvas.drawPath(rightHorn, paint);
      canvas.drawPath(core, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OryxApexPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.useSmallCut != useSmallCut;
}
