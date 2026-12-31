import 'package:material_ui/material_ui.dart';

/// Exact design tokens extracted from `handoff-orixofit-final/tokens.json`
/// and the 6 screen design documents (`1:25`, `1:58`, `1:97`, `1:136`, `18:31`, `18:61`).
abstract final class FigmaOrixoColors {
  static const Color background = Color(0xFF000000);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDisabled = Color(0xFF17233B);

  static const Color badgeSurface = Color(0xFF0C0C0C);
  static const Color badgeDot = Color(0xFF2455FF);

  static const Color textSecondary = Color(0xFFB6BECC);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color appLabel = Color(0xFFB4B4B4);
  static const Color overline = Color(0xFF7A8497);

  static const Color inputSurface = Color(0xFF101319);
  static const Color inputBorder = Color(0xFF64748B);
  static const Color inputFocus = Color(0xFF8AB4FF);
  static const Color countryCode = Color(0xFFA8B6CE);
  static const Color inputDivider = Color(0xFF273142);

  static const Color errorBorder = Color(0xFFF36B7F);
  static const Color errorText = Color(0xFFF59AAC);

  static const Color checkingFill = Color(0xFF101C32);
  static const Color checkingBorder = Color(0xFF3F78DF);
  static const Color successFill = Color(0xFF15803D);
  static const Color successBorder = Color(0xFF4ADE80);

  static const Color orbitStroke = Color(0xFF142039);
  static const Color precisionMark = Color(0xFF2A3F68);
  static const Color orbitBeacon = Color(0xFF528BFF);
  static const Color progressTrack = Color(0xFF19202C);
  static const Color leadingLight = Color(0xFFA7C6FF);
  static const Color stageDotInactive = Color(0xFF303744);
}

/// Exact asset paths copied verbatim from `handoff-orixofit-final/assets/`.
abstract final class FigmaOrixoAssets {
  static const String brandSymbol = 'assets/images/figma/brand_symbol.png';
  static const String slide1Hero = 'assets/images/figma/slide_1_hero.png';
  static const String slide2Hero = 'assets/images/figma/slide_2_hero.png';
  static const String slide3Hero = 'assets/images/figma/slide_3_hero.png';
  static const String authPhoneHero = 'assets/images/figma/auth_phone_hero.png';
  static const String authOtpHero = 'assets/images/figma/auth_otp_hero.png';
}

/// Typography helpers matching Figma's `Modam` (bundled as `ModamPro`)
/// and `SF Pro` (native system SF Pro on Apple devices with clean fallback).
abstract final class FigmaOrixoType {
  static const List<String> sfFallback = [
    '.SF Pro Text',
    '-apple-system',
    'BlinkMacSystemFont',
    'SF Pro',
    'ModamPro',
  ];

  static TextStyle sf({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = FigmaOrixoColors.pureWhite,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: '.SF Pro Text',
      fontFamilyFallback: sfFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle modam({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = FigmaOrixoColors.pureWhite,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'ModamPro',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }
}

/// Top-left `orixofit` brand symbol + label header (`x=24, y=70.5` at 390×844).
class FigmaTopBrandHeader extends StatelessWidget {
  const FigmaTopBrandHeader({
    super.key,
    required this.topOffset,
  });

  final double topOffset;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 24,
      top: topOffset,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              FigmaOrixoAssets.brandSymbol,
              width: 28,
              height: 28,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            Text(
              'orixofit',
              style: FigmaOrixoType.sf(
                size: 12,
                weight: FontWeight.w600,
                color: FigmaOrixoColors.appLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Exact 7-stop linear vertical hero fade to pure carbon black (`#000000`).
class FigmaHeroFadeOverlay extends StatelessWidget {
  const FigmaHeroFadeOverlay({
    super.key,
    this.isAuth = false,
  });

  final bool isAuth;

  @override
  Widget build(BuildContext context) {
    final stops = isAuth
        ? const [0.0, 0.215, 0.415, 0.545, 0.675, 0.815, 1.0]
        : const [0.0, 0.18, 0.38, 0.51, 0.64, 0.78, 1.0];
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: stops,
            colors: const [
              Color(0x7A000000), // 0.48
              Color(0x14000000), // 0.08
              Color(0x1F000000), // 0.12
              Color(0x91000000), // 0.57
              Color(0xE6000000), // 0.90
              Color(0xFF000000), // 1.00
              Color(0xFF000000), // 1.00
            ],
          ),
        ),
      ),
    );
  }
}
