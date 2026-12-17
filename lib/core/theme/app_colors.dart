// import 'package:flutter/material.dart';

// /// Red + Blue demo palette on a deep navy base.
// class AppColors {
//   AppColors._();

//   static const Color bg = Color(0xFF0A1128);
//   static const Color bgDeep = Color(0xFF060B1A);
//   static const Color surface = Color(0xFF121C3D);
//   static const Color surfaceHigh = Color(0xFF1A2650);
//   static const Color border = Color(0xFF26346B);

//   static const Color blue = Color(0xFF2F6BFF);
//   static const Color blueLight = Color(0xFF6E9BFF);
//   static const Color blueDark = Color(0xFF1A3FA8);

//   static const Color red = Color(0xFFE53945);
//   static const Color redLight = Color(0xFFFF6B75);
//   static const Color redDark = Color(0xFFB0202B);

//   static const Color yellow = Color(0xFFFFC928); // dongle connected
//   static const Color green = Color(0xFF22C55E); // pass
//   static const Color grey = Color(0xFF6B7699); // offline

//   static const Color textPrimary = Color(0xFFF2F5FF);
//   static const Color textSecondary = Color(0xFF9AA6CC);

//   static const List<Color> blueGradient = [blue, Color.fromARGB(255, 57, 93, 190)];
//   static const List<Color> redGradient = [red, redDark];
//   static const List<Color> brandGradient = [blue, red];
// }

import 'package:flutter/material.dart';

/// White + Black + Blue + Red.
/// Black header bars, white cards on a soft white page, royal blue for main
/// actions, red for flash / danger, near-black text.
class AppColors {
  AppColors._();

  // Page and cards (light)
  static const Color bg = Color(0xFFF3F5F9); // page background (soft white)
  static const Color bgDeep = Color(0xFFF8FAFC); // inside boxes: fields, log, tiles
  static const Color surface = Color(0xFFFFFFFF); // cards
  static const Color surfaceHigh = Color(0xFFEEF2F7); // hover / snackbar
  static const Color border = Color(0xFFE2E8F0);

  // Black (header bars, login brand panel)
  static const Color black = Color(0xFF0B0F19);
  static const Color blackSoft = Color(0xFF151B2B);

  // Blue (main colour)
  static const Color blue = Color(0xFF1D4ED8);
  static const Color blueLight = Color(0xFF3B82F6);
  static const Color blueDark = Color(0xFF1E3A8A);

  // Red (accent / danger)
  static const Color red = Color(0xFFDC2626);
  static const Color redLight = Color(0xFFEF4444);
  static const Color redDark = Color(0xFF991B1B);

  // Status
  static const Color yellow = Color(0xFFF59E0B); // dongle idle / connected
  static const Color green = Color(0xFF16A34A); // pass / online
  static const Color grey = Color(0xFF94A3B8);

  // Text
  static const Color textPrimary = Color(0xFF0F172A); // near black
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textOnDark = Color(0xFFF8FAFC);
  static const Color textOnDarkSoft = Color(0xFFA5B0C5);

  static const List<Color> blueGradient = [blueLight, blue];
  static const List<Color> redGradient = [redLight, red];
  static const List<Color> brandGradient = [blue, red];

  /// Soft shadow for white cards.
  static List<BoxShadow> get cardShadow => [
        BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.06), blurRadius: 18, offset: const Offset(0, 6)),
      ];
}