import 'package:material_ui/material_ui.dart';

/// Colour palette: deep navy / purple menus with bright, toy-like accents.
class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF0F0C2E);
  static const Color navy2 = Color(0xFF181347);
  static const Color indigo = Color(0xFF261C69);
  static const Color indigoLight = Color(0xFF3A2C8F);
  static const Color panel = Color(0xFF221A5C);
  static const Color panelBorder = Color(0xFF5B4BC4);

  static const Color cyan = Color(0xFF33DDF0);
  static const Color yellow = Color(0xFFFFC83A);
  static const Color orange = Color(0xFFFF9A2E);
  static const Color green = Color(0xFF2EC46E);
  static const Color blue = Color(0xFF2E8BFF);
  static const Color red = Color(0xFFF2475B);
  static const Color pink = Color(0xFFFF5C8A);
  static const Color purple = Color(0xFF6A45D6);
  static const Color violet = Color(0xFFA35CFF);

  static const Color textDim = Color(0xFFB8B1E8);
  static const Color textFaint = Color(0xFF8077C2);

  /// Colours used for the decorative puzzle pieces.
  static const List<Color> pieceColors = [red, yellow, green, blue, violet, orange];

  static Color darken(Color c, [double amount = 0.2]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  static Color lighten(Color c, [double amount = 0.15]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}

/// Typography helpers. "Lilita" is a chunky display face for titles and
/// buttons; "Fredoka" is a rounded variable font for body text.
class AppText {
  AppText._();

  static TextStyle display(double size, {Color color = Colors.white, double depth = 0.08}) {
    return TextStyle(
      fontFamily: 'Lilita',
      fontSize: size,
      color: color,
      letterSpacing: 0.6,
      height: 1.1,
      shadows: [Shadow(color: Colors.black.withValues(alpha: 0.45), offset: Offset(0, size * depth))],
    );
  }

  static TextStyle body(double size, {FontWeight weight = FontWeight.w500, Color color = Colors.white}) {
    return TextStyle(
      fontFamily: 'Fredoka',
      fontSize: size,
      color: color,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.25,
    );
  }
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.navy,
    fontFamily: 'Fredoka',
    colorScheme: const ColorScheme.dark(
      primary: AppColors.green,
      secondary: AppColors.yellow,
      surface: AppColors.panel,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.indigoLight,
      contentTextStyle: AppText.body(15, weight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
