import 'package:flutter/material.dart';

class AppColors {
  static const sage = Color(0xFF537A6D);
  static const deep = Color(0xFF264645);
  static const background = Color(0xFFF8F8F4);
  static const surface = Color(0xFFFFFFFF);
  static const soft = Color(0xFFE5E7DB);
  static const border = Color(0xFFDCDFD6);
  static const ink = Color(0xFF141A19);
  static const textSecondary = Color(0xFF66706C);
  static const danger = Color(0xFFB4363C);
  static const alertBg = Color(0xFFF8E1D6);
  static const alertAccent = Color(0xFF9E4329);
  static const systemBg = Color(0xFFFBF3E1);
  static const systemBorder = Color(0xFFD99A3D);
  static const mapDark = Color(0xFF344655);
  static const vehicle = Color(0xFF3F86E0);

  static const primary = sage;
  static const primaryBright = deep;
  static const navy = mapDark;
  static const teal = deep;
  static const success = sage;
  static const successSoft = soft;
  static const alertBorder = alertAccent;
  static const alertText = alertAccent;
  static const bubbleIn = soft;
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.sage,
      primary: AppColors.sage,
      surface: AppColors.surface,
      error: AppColors.danger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
    ),
  );
}
