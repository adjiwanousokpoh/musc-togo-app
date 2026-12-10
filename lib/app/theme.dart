import 'package:material_ui/material_ui.dart';

/// Couleurs MUSC TOGO.
///
/// Décision du 9 déc. 2026 : rouge dominant, noir en accent. Les valeurs
/// exactes sont provisoires en attendant la charte graphique (T02) ; le rouge
/// reprend celui du drapeau togolais. Garder `musc_red` dans
/// android/app/src/main/res/values/colors.xml aligné sur [MuscColors.red].
/// Palette (maquettes Claude Design, d'après le logo, décision du 9 déc.).
abstract final class MuscColors {
  /// Rouge vif : fonds pleine page (splash).
  static const red = Color(0xFFC4161C);

  /// Rouge profond : fonds des écrans.
  static const redDark = Color(0xFF9B1117);

  /// Texte secondaire sur fond rouge.
  static const redTint = Color(0xFFFFD9D9);

  /// Boutons retour, cartes.
  static const black = Color(0xFF000000);

  /// Action principale, étape en cours, sélection.
  static const yellow = Color(0xFFF5E400);

  /// Réussite et validation.
  static const green = Color(0xFF00703C);

  static const white = Color(0xFFFFFFFF);
}

/// Familles de polices embarquées (pubspec.yaml).
abstract final class MuscFonts {
  static const text = 'Inter';
  static const display = 'Anton';
}

abstract final class MuscTheme {
  static ThemeData light() => _build(Brightness.light);

  /// Thème sombre (utile pendant les projections du soir).
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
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
