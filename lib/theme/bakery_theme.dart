import 'package:material_ui/material_ui.dart';

class BakeryColors {
  BakeryColors._();

  static const Color creamBg = Color(0xFFFFF7EB);
  static const Color parchment = Color(0xFFF6E7D0);
  static const Color warmOak = Color(0xFFD8A068);
  static const Color cinnamon = Color(0xFF9C5229);
  static const Color espresso = Color(0xFF2D1911);
  static const Color espressoMuted = Color(0xFF6B4736);
  static const Color goldenYeast = Color(0xFFF5A623);
  static const Color goldenGlow = Color(0xFFFFD86B);
  static const Color strawberry = Color(0xFFD9534F);
  static const Color mintChill = Color(0xFF4FB3AE);
  static const Color ovenBrick = Color(0xFF5A2A1C);
  static const Color emberOrange = Color(0xFFFF7A2F);
  static const Color emeraldOk = Color(0xFF3E9C5C);
}

class BakeryTheme {
  BakeryTheme._();

  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: BakeryColors.goldenYeast,
      brightness: Brightness.light,
      surface: BakeryColors.creamBg,
      primary: BakeryColors.cinnamon,
      secondary: BakeryColors.goldenYeast,
      onSurface: BakeryColors.espresso,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: BakeryColors.creamBg,
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontWeight: FontWeight.w900,
          color: BakeryColors.espresso,
          letterSpacing: -0.5,
        ),
        headlineSmall: TextStyle(
          fontWeight: FontWeight.w800,
          color: BakeryColors.espresso,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w700,
          color: BakeryColors.espresso,
        ),
        bodyMedium: TextStyle(
          color: BakeryColors.espresso,
          height: 1.35,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BakeryColors.cinnamon,
          foregroundColor: BakeryColors.creamBg,
          elevation: 3,
          shadowColor: BakeryColors.espresso.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: BakeryColors.espresso, width: 2),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
