import 'package:material_ui/material_ui.dart';

@immutable
class NacarTokens extends ThemeExtension<NacarTokens> {
  const NacarTokens({
    required this.bg,
    required this.card,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.chip,
    required this.rose,
    required this.rose2,
    required this.roseSoft,
    required this.gold,
    required this.goldSoft,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warn,
    required this.warnSoft,
    required this.pearl,
    required this.selectedCardBg,
    required this.disabledButtonBg,
    required this.toggleOffBg,
    required this.sheetGrabber,
    required this.toastActionColor,
    required this.starOffColor,
    required this.goldTagText,
    required this.goldBannerText,
    required this.goldLockText,
    required this.warnBoxText,
    required this.successBoxText,
    required this.promoAccentText,
    required this.pillSparkIcon,
    required this.sheetScrim,
    required this.white,
    required this.transparent,
  });

  final Color bg;
  final Color card;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color line;
  final Color chip;
  final Color rose;
  final Color rose2;
  final Color roseSoft;
  final Color gold;
  final Color goldSoft;
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warn;
  final Color warnSoft;
  final LinearGradient pearl;

  // Auxiliary palette tokens from the HTML prototype
  final Color selectedCardBg;
  final Color disabledButtonBg;
  final Color toggleOffBg;
  final Color sheetGrabber;
  final Color toastActionColor;
  final Color starOffColor;
  final Color goldTagText;
  final Color goldBannerText;
  final Color goldLockText;
  final Color warnBoxText;
  final Color successBoxText;
  final Color promoAccentText;
  final Color pillSparkIcon;
  final Color sheetScrim;
  final Color white;
  final Color transparent;

  // Radii (Section 3)
  static const double cardRadius = 22.0;
  static const double buttonRadius = 18.0;
  static const double buttonSmallRadius = 15.0;
  static const double serviceThumbRadius = 18.0;
  static const double chipRadius = 20.0;
  static const double chipSmallRadius = 17.0;
  static const double tabBarRadius = 28.0;
  static const double bottomSheetRadius = 32.0;
  static const double slotRadius = 15.0;
  static const double dayStripRadius = 18.0;
  static const double fieldRadius = 17.0;

  // Heights & dimensions (Section 3)
  static const double buttonHeight = 56.0;
  static const double buttonSmallHeight = 46.0;
  static const double fieldHeight = 56.0;
  static const double chipHeight = 40.0;
  static const double chipSmallHeight = 34.0;
  static const double slotHeight = 50.0;
  static const double dayStripHeight = 82.0;
  static const double dayStripWidth = 58.0;
  static const double tabBarHeight = 76.0;
  static const double tabBarHorizontalMargin = 14.0;
  static const double tabBarBottomMargin = 24.0;
  static const double slideTrackHeight = 62.0;
  static const double slideKnobSize = 52.0;

  // Gradients & Shadows
  static const LinearGradient pearlGradient = LinearGradient(
    begin: Alignment(-0.707, -0.707),
    end: Alignment(0.707, 0.707),
    stops: [0.0, 0.34, 0.58, 0.78, 1.0],
    colors: [
      Color(0xFFFCF6F2),
      Color(0xFFF1E1E6),
      Color(0xFFE6E5EE),
      Color(0xFFEEE9E0),
      Color(0xFFFBF3EE),
    ],
  );

  static const List<Color> pearlSweepColors = [
    Color(0xFFF4D9DF),
    Color(0xFFE3E4F0),
    Color(0xFFF2E8D9),
    Color(0xFFE9D3E2),
    Color(0xFFDCE8E8),
    Color(0xFFF4D9DF),
  ];

  static const List<Color> splashRingGradientColors = [
    Color(0xFFC77486),
    Color(0xFFB88A52),
    Color(0xFF9F8FB8),
    Color(0xFF9F4A5B),
  ];

  static const Color splashOrb1 = Color(0xFFF2D3DB);
  static const Color splashOrb2 = Color(0xFFDDE1F0);
  static const Color splashOrb3 = Color(0xFFF1E4CF);
  static const Color loginOrb1 = Color(0xFFF1D9E0);
  static const Color loginOrb2 = Color(0xFFE3E6F0);

  static const LinearGradient onboarding1Gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.55, 1.0],
    colors: [
      Color(0xFFF4DDE3),
      Color(0xFFEADDE9),
      Color(0xFFF4ECE4),
    ],
  );

  static const LinearGradient onboarding2Gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.55, 1.0],
    colors: [
      Color(0xFFE6DEF0),
      Color(0xFFF2E1E7),
      Color(0xFFF6EEE6),
    ],
  );

  static const LinearGradient onboarding3Gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.55, 1.0],
    colors: [
      Color(0xFFF3E6D6),
      Color(0xFFF2E0E4),
      Color(0xFFE5E4F0),
    ],
  );

  static const Color onboardingBarTrack = Color(0xFFE5D6D3);

  static const LinearGradient visaCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B2A30), Color(0xFF7F3445)],
  );

  static const LinearGradient mastercardCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5E4C46), Color(0xFFB88A52)],
  );

  static const LinearGradient slideFillPrimaryGradient = LinearGradient(
    colors: [Color(0xFF8C3D4E), Color(0xFFB05C6E)],
  );

  static const LinearGradient slideFillSuccessGradient = LinearGradient(
    colors: [Color(0xFF256A49), Color(0xFF3A9467)],
  );

  static const LinearGradient slideFillDangerGradient = LinearGradient(
    colors: [Color(0xFF8E2A2A), Color(0xFFC95555)],
  );

  static const LinearGradient slideFillDangerDoneGradient = LinearGradient(
    colors: [Color(0xFF1E1619), Color(0xFF3A2C31)],
  );

  static const List<Color> skeletonGradientColors = [
    Color(0xFFF1E6E2),
    Color(0xFFF8EFEC),
    Color(0xFFF1E6E2),
  ];

  static const Color mapBgColor = Color(0xFFF3E9E4);
  static const Color mapWaterColor = Color(0xFFDCE6EA);
  static const Color mapBlockColor = Color(0xFFE6D6CF);
  static const Color salonWaveColor = Color(0xFFF1DDE2);

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x285A2832),
      offset: Offset(0, 12),
      blurRadius: 28,
      spreadRadius: -14,
    ),
  ];

  static const List<BoxShadow> primaryButtonShadow = [
    BoxShadow(
      color: Color(0x667F3445),
      offset: Offset(0, 14),
      blurRadius: 26,
      spreadRadius: -12,
    ),
  ];

  static const List<BoxShadow> dangerButtonShadow = [
    BoxShadow(
      color: Color(0x66B93838),
      offset: Offset(0, 14),
      blurRadius: 26,
      spreadRadius: -12,
    ),
  ];

  static const List<BoxShadow> tabBarShadow = [
    BoxShadow(
      color: Color(0x405A2832),
      offset: Offset(0, 18),
      blurRadius: 40,
      spreadRadius: -18,
    ),
  ];

  static const NacarTokens light = NacarTokens(
    bg: Color(0xFFF8F1ED),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF2B2024),
    ink2: Color(0xFF7A6B70),
    ink3: Color(0xFFAE9FA4),
    line: Color(0xFFEEE2DD),
    chip: Color(0xFFF1E5E1),
    rose: Color(0xFF9F4A5B),
    rose2: Color(0xFF7F3445),
    roseSoft: Color(0xFFF5E3E5),
    gold: Color(0xFFB88A52),
    goldSoft: Color(0xFFF6EDE1),
    success: Color(0xFF2E7D57),
    successSoft: Color(0xFFE3F1E9),
    danger: Color(0xFFB93838),
    dangerSoft: Color(0xFFF8E5E3),
    warn: Color(0xFFB4691F),
    warnSoft: Color(0xFFFBEEDF),
    pearl: pearlGradient,
    selectedCardBg: Color(0xFFFFFBFA),
    disabledButtonBg: Color(0xFFD8C5C8),
    toggleOffBg: Color(0xFFE3D6D2),
    sheetGrabber: Color(0xFFDCCBC7),
    toastActionColor: Color(0xFFF2B8C4),
    starOffColor: Color(0xFFE6D9D4),
    goldTagText: Color(0xFF8A6334),
    goldBannerText: Color(0xFF7A5630),
    goldLockText: Color(0xFF6E5135),
    warnBoxText: Color(0xFF7A4815),
    successBoxText: Color(0xFF245E43),
    promoAccentText: Color(0xFFE7B7C2),
    pillSparkIcon: Color(0xFFE9C9A0),
    sheetScrim: Color(0x6B2B2024),
    white: Color(0xFFFFFFFF),
    transparent: Color(0x00000000),
  );

  @override
  NacarTokens copyWith({
    Color? bg,
    Color? card,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? line,
    Color? chip,
    Color? rose,
    Color? rose2,
    Color? roseSoft,
    Color? gold,
    Color? goldSoft,
    Color? success,
    Color? successSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warn,
    Color? warnSoft,
    LinearGradient? pearl,
    Color? selectedCardBg,
    Color? disabledButtonBg,
    Color? toggleOffBg,
    Color? sheetGrabber,
    Color? toastActionColor,
    Color? starOffColor,
    Color? goldTagText,
    Color? goldBannerText,
    Color? goldLockText,
    Color? warnBoxText,
    Color? successBoxText,
    Color? promoAccentText,
    Color? pillSparkIcon,
    Color? sheetScrim,
    Color? white,
    Color? transparent,
  }) {
    return NacarTokens(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      line: line ?? this.line,
      chip: chip ?? this.chip,
      rose: rose ?? this.rose,
      rose2: rose2 ?? this.rose2,
      roseSoft: roseSoft ?? this.roseSoft,
      gold: gold ?? this.gold,
      goldSoft: goldSoft ?? this.goldSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warn: warn ?? this.warn,
      warnSoft: warnSoft ?? this.warnSoft,
      pearl: pearl ?? this.pearl,
      selectedCardBg: selectedCardBg ?? this.selectedCardBg,
      disabledButtonBg: disabledButtonBg ?? this.disabledButtonBg,
      toggleOffBg: toggleOffBg ?? this.toggleOffBg,
      sheetGrabber: sheetGrabber ?? this.sheetGrabber,
      toastActionColor: toastActionColor ?? this.toastActionColor,
      starOffColor: starOffColor ?? this.starOffColor,
      goldTagText: goldTagText ?? this.goldTagText,
      goldBannerText: goldBannerText ?? this.goldBannerText,
      goldLockText: goldLockText ?? this.goldLockText,
      warnBoxText: warnBoxText ?? this.warnBoxText,
      successBoxText: successBoxText ?? this.successBoxText,
      promoAccentText: promoAccentText ?? this.promoAccentText,
      pillSparkIcon: pillSparkIcon ?? this.pillSparkIcon,
      sheetScrim: sheetScrim ?? this.sheetScrim,
      white: white ?? this.white,
      transparent: transparent ?? this.transparent,
    );
  }

  @override
  NacarTokens lerp(ThemeExtension<NacarTokens>? other, double t) {
    if (other is! NacarTokens) return this;
    return NacarTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      ink3: Color.lerp(ink3, other.ink3, t)!,
      line: Color.lerp(line, other.line, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      rose: Color.lerp(rose, other.rose, t)!,
      rose2: Color.lerp(rose2, other.rose2, t)!,
      roseSoft: Color.lerp(roseSoft, other.roseSoft, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnSoft: Color.lerp(warnSoft, other.warnSoft, t)!,
      pearl: LinearGradient.lerp(pearl, other.pearl, t)!,
      selectedCardBg: Color.lerp(selectedCardBg, other.selectedCardBg, t)!,
      disabledButtonBg: Color.lerp(disabledButtonBg, other.disabledButtonBg, t)!,
      toggleOffBg: Color.lerp(toggleOffBg, other.toggleOffBg, t)!,
      sheetGrabber: Color.lerp(sheetGrabber, other.sheetGrabber, t)!,
      toastActionColor: Color.lerp(toastActionColor, other.toastActionColor, t)!,
      starOffColor: Color.lerp(starOffColor, other.starOffColor, t)!,
      goldTagText: Color.lerp(goldTagText, other.goldTagText, t)!,
      goldBannerText: Color.lerp(goldBannerText, other.goldBannerText, t)!,
      goldLockText: Color.lerp(goldLockText, other.goldLockText, t)!,
      warnBoxText: Color.lerp(warnBoxText, other.warnBoxText, t)!,
      successBoxText: Color.lerp(successBoxText, other.successBoxText, t)!,
      promoAccentText: Color.lerp(promoAccentText, other.promoAccentText, t)!,
      pillSparkIcon: Color.lerp(pillSparkIcon, other.pillSparkIcon, t)!,
      sheetScrim: Color.lerp(sheetScrim, other.sheetScrim, t)!,
      white: Color.lerp(white, other.white, t)!,
      transparent: Color.lerp(transparent, other.transparent, t)!,
    );
  }
}

extension NacarTokensContext on BuildContext {
  NacarTokens get tokens =>
      Theme.of(this).extension<NacarTokens>() ?? NacarTokens.light;
}
