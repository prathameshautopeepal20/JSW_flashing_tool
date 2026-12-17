// import 'package:flutter/material.dart';

// import 'app_colors.dart';

// class AppTheme {
//   AppTheme._();

//   static OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide(color: c, width: w),
//       );

//   static ThemeData get dark {
//     final base = ThemeData.dark(useMaterial3: true);
//     return base.copyWith(
//       scaffoldBackgroundColor: AppColors.bg,
//       colorScheme: const ColorScheme.dark(
//         primary: AppColors.blue,
//         secondary: AppColors.red,
//         surface: AppColors.surface,
//         error: AppColors.red,
//       ),
//       textTheme: base.textTheme.apply(
//         bodyColor: AppColors.textPrimary,
//         displayColor: AppColors.textPrimary,
//         fontFamily: 'Segoe UI',
//       ),
//       dividerColor: AppColors.border,
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: AppColors.bgDeep,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//         border: _border(AppColors.border),
//         enabledBorder: _border(AppColors.border),
//         disabledBorder: _border(AppColors.border.withOpacity(0.5)),
//         focusedBorder: _border(AppColors.blue, 1.6),
//         errorBorder: _border(AppColors.red),
//         focusedErrorBorder: _border(AppColors.red, 1.6),
//         labelStyle: const TextStyle(color: AppColors.textSecondary),
//         hintStyle: const TextStyle(color: AppColors.grey),
//         prefixIconColor: AppColors.textSecondary,
//         suffixIconColor: AppColors.textSecondary,
//       ),
//       tooltipTheme: TooltipThemeData(
//         decoration: BoxDecoration(
//           color: AppColors.surfaceHigh,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: AppColors.border),
//         ),
//         textStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
//       ),
//       scrollbarTheme: ScrollbarThemeData(
//         thumbColor: MaterialStateProperty.all(AppColors.border),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );

  static ThemeData get dark => light; // old name kept so main.dart needs no change

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.blue,
        secondary: AppColors.red,
        surface: AppColors.surface,
        error: AppColors.red,
        onPrimary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
        fontFamily: 'Segoe UI',
      ),
      iconTheme: const IconThemeData(color: AppColors.textSecondary),
      dividerColor: AppColors.border,
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.blue),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.blue,
        selectionColor: AppColors.blue.withOpacity(0.2),
        selectionHandleColor: AppColors.blue,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgDeep,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        disabledBorder: _border(AppColors.border.withOpacity(0.6)),
        focusedBorder: _border(AppColors.blue, 1.6),
        errorBorder: _border(AppColors.red),
        focusedErrorBorder: _border(AppColors.red, 1.6),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        floatingLabelStyle: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w600),
        hintStyle: const TextStyle(color: AppColors.grey),
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith(
          (s) => s.contains(MaterialState.selected) ? AppColors.blue : Colors.transparent,
        ),
        checkColor: MaterialStateProperty.all(Colors.white),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.textPrimary),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: MaterialStateProperty.all(AppColors.grey.withOpacity(0.5)),
      ),
    );
  }
}