import 'package:material_ui/material_ui.dart';

/// Couleurs MUSC TOGO.
///
/// Décision du 9 déc. 2026 : rouge dominant, noir en accent. Les valeurs
/// exactes sont provisoires en attendant la charte graphique (T02) ; le rouge
/// reprend celui du drapeau togolais. Garder `musc_red` dans
/// android/app/src/main/res/values/colors.xml aligné sur [MuscColors.red].
abstract final class MuscColors {
  static const red = Color(0xFFD21034);
  static const redDark = Color(0xFF9E0B26);
  static const black = Color(0xFF111111);
  static const white = Color(0xFFFFFFFF);
}

abstract final class MuscTheme {
  static ThemeData light() => _build(Brightness.light);

  /// Thème sombre (utile pendant les projections du soir).
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: MuscColors.red,
      brightness: brightness,
    ).copyWith(
      primary: MuscColors.red,
      onPrimary: MuscColors.white,
      secondary: MuscColors.black,
      onSecondary: MuscColors.white,
    );

    return ThemeData(
      colorScheme: scheme,
      brightness: brightness,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // Boutons d'au moins 48 px de haut (exigence : 44 px minimum).
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
