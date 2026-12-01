import 'package:material_ui/material_ui.dart';
import 'nacar_tokens.dart';

abstract final class NacarTypography {
  static const String displayFamily = 'Cormorant Garamond';
  static const String bodyFamily = 'Jost';

  static const List<FontFeature> liningFeatures = [
    FontFeature.liningFigures(),
  ];

  static TextStyle cormorant({
    double size = 26,
    FontWeight weight = FontWeight.w600,
    FontStyle style = FontStyle.normal,
    Color? color,
    double height = 1.1,
    double? letterSpacing,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      color: color ?? NacarTokens.light.ink,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration ?? TextDecoration.none,
      decorationColor: decorationColor,
      fontFeatures: liningFeatures,
    );
  }

  static TextStyle script({
    double size = 24,
    Color? color,
    double height = 1.1,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w500,
      fontStyle: FontStyle.italic,
      color: color ?? NacarTokens.light.rose,
      height: height,
      decoration: TextDecoration.none,
      fontFeatures: liningFeatures,
    );
  }

  static TextStyle jost({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    FontStyle style = FontStyle.normal,
    Color? color,
    double height = 1.35,
    double? letterSpacing,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      color: color ?? NacarTokens.light.ink,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration ?? TextDecoration.none,
      decorationColor: decorationColor,
      fontFeatures: liningFeatures,
    );
  }

  static TextStyle wordmark({
    double size = 15,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: size,
      fontWeight: FontWeight.w500,
      color: color ?? NacarTokens.light.ink,
      height: 1.0,
      letterSpacing: size * 0.3,
      decoration: TextDecoration.none,
      fontFeatures: liningFeatures,
    );
  }
}

ThemeData buildNacarTheme() {
  const t = NacarTokens.light;
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: t.bg,
    fontFamily: NacarTypography.bodyFamily,
    colorScheme: ColorScheme.light(
      primary: t.rose,
      secondary: t.gold,
      surface: t.card,
      error: t.danger,
      onPrimary: t.white,
      onSecondary: t.white,
      onSurface: t.ink,
      onError: t.white,
    ),
    extensions: const <ThemeExtension<dynamic>>[t],
  );
}
