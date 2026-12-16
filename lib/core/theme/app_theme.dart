import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF2F76B5);
  static const primaryBright = Color(0xFF2B7BE0);
  static const navy = Color(0xFF1F4E74);
  static const teal = Color(0xFF2B5566);
  static const ink = Color(0xFF111C2E);
  static const textSecondary = Color(0xFF5B6472);
  static const background = Color(0xFFF3F5F8);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFD5DAE1);
  static const success = Color(0xFF1E8E4A);
  static const successSoft = Color(0xFFDFF3E6);
  static const danger = Color(0xFFD9342B);
  static const alertBg = Color(0xFFFDEEC2);
  static const alertBorder = Color(0xFFC8432F);
  static const alertText = Color(0xFF8E1B12);
  static const bubbleIn = Color(0xFFDBE9E8);
  static const systemBg = Color(0xFFF0F0F0);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
      error: AppColors.danger,
    ),
  );
}
