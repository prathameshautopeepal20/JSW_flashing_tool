import 'package:flutter/material.dart';

/// Red + Blue demo palette on a deep navy base.
class AppColors {
  AppColors._();

  static const Color bg = Color(0xFF0A1128);
  static const Color bgDeep = Color(0xFF060B1A);
  static const Color surface = Color(0xFF121C3D);
  static const Color surfaceHigh = Color(0xFF1A2650);
  static const Color border = Color(0xFF26346B);

  static const Color blue = Color(0xFF2F6BFF);
  static const Color blueLight = Color(0xFF6E9BFF);
  static const Color blueDark = Color(0xFF1A3FA8);

  static const Color red = Color(0xFFE53945);
  static const Color redLight = Color(0xFFFF6B75);
  static const Color redDark = Color(0xFFB0202B);

  static const Color yellow = Color(0xFFFFC928); // dongle connected
  static const Color green = Color(0xFF22C55E); // pass
  static const Color grey = Color(0xFF6B7699); // offline

  static const Color textPrimary = Color(0xFFF2F5FF);
  static const Color textSecondary = Color(0xFF9AA6CC);

  static const List<Color> blueGradient = [blue, Color.fromARGB(255, 57, 93, 190)];
  static const List<Color> redGradient = [red, redDark];
  static const List<Color> brandGradient = [blue, red];
}
