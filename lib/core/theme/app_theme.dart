import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        surface: AppColors.surface,
      ),
      fontFamily: 'Pretendard',
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: _text(36, FontWeight.w700, height: 1.15),
        displayMedium: _text(30, FontWeight.w700, height: 1.15),
        headlineLarge: _text(28, FontWeight.w700, height: 1.2),
        headlineMedium: _text(24, FontWeight.w700, height: 1.25),
        titleLarge: _text(20, FontWeight.w700, height: 1.3),
        titleMedium: _text(17, FontWeight.w600, height: 1.35),
        bodyLarge: _text(16, FontWeight.w400, height: 1.5),
        bodyMedium: _text(14, FontWeight.w400, height: 1.5),
        bodySmall: _text(12, FontWeight.w400, height: 1.45),
        labelLarge: _text(14, FontWeight.w600, height: 1.3),
        labelMedium: _text(12, FontWeight.w600, height: 1.3),
        labelSmall: _text(12, FontWeight.w500, height: 1.3),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: const CardTheme(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: _text(14, FontWeight.w500, color: AppColors.secondaryText),
        hintStyle: _text(14, FontWeight.w400, color: AppColors.secondaryText),
        border: _inputBorder(AppColors.border),
        enabledBorder: _inputBorder(AppColors.border),
        focusedBorder: _inputBorder(AppColors.primary, width: 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          textStyle: _text(15, FontWeight.w700, color: Colors.white),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: AppColors.border),
          textStyle: _text(14, FontWeight.w600),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => _text(
            12,
            states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }

  static TextStyle english({
    double size = 14,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.text,
    double height = 1.3,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Montserrat',
      fontSize: size < 12 ? 12 : size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle _text(
    double size,
    FontWeight weight, {
    Color color = AppColors.text,
    double height = 1.4,
  }) {
    return TextStyle(
      fontFamily: 'Pretendard',
      fontSize: size < 12 ? 12 : size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
