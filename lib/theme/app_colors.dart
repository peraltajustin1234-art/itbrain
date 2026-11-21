import 'package:flutter/material.dart';

/// ITBrain's colors in one place. Each accent has one job.
class AppColors {
  // Base: soft blue, black and white.
  static const Color blue = Color(0xFF5A9FE8);
  static const Color softBlue = Color(0xFF7DB7F5);
  static const Color pale = Color(0xFFDCEBFB);
  static const Color paleLight = Color(0xFFEEF4FF);
  static const Color navy = Color(0xFF131C26);
  static const Color navyLight = Color(0xFF2B4A73);
  static const Color gray = Color(0xFF717782);
  static const Color background = Color(0xFFF4F8FE);
  static const Color border = Color(0xFFE3EAF3);

  // Accents.
  static const Color amber = Color(0xFFFFB547); // XP, points, trophies
  static const Color mint = Color(0xFF4CAF82); // correct, wins, progress
  static const Color lavender = Color(0xFFB9A7F5); // duels and matches
  static const Color coral = Color(0xFFE57373); // wrong answers, losses

  /// For hero areas such as the lobby header and the result screen.
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navyLight],
  );

  /// One color for each quiz category (falls back to blue).
  static Color category(String name) {
    final n = name.toLowerCase();
    if (n.contains('network')) return const Color(0xFF26A69A);
    if (n.contains('program') || n.contains('code')) return lavender;
    if (n.contains('data')) return amber;
    if (n.contains('secur')) return coral;
    if (n.contains('hardware')) return const Color(0xFF8D99AE);
    return blue;
  }
}
