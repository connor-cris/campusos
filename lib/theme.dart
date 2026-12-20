import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF0B2F5B);
  static const teal = Color(0xFF0E9F8E);
  static const blue = Color(0xFF1D5FD0);
  static const ink = Color(0xFF0F172A);
  static const mute = Color(0xFF64748B);
  static const line = Color(0xFFE3EAF3);
  static const bg = Color(0xFFF5F8FC);
  static const red = Color(0xFFEF4444);
  static const amber = Color(0xFFF59E0B);
  static const green = Color(0xFF22A06B);
  static const purple = Color(0xFF7C3AED);
  static const orange = Color(0xFFF97316);
}

ThemeData appTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    primary: AppColors.navy,
    secondary: AppColors.teal,
  );
  OutlineInputBorder borde(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          color: AppColors.ink, fontSize: 20, fontWeight: FontWeight.w700),
      iconTheme: IconThemeData(color: AppColors.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: borde(const Color(0xFFD5DFEC)),
      enabledBorder: borde(const Color(0xFFD5DFEC)),
      focusedBorder: borde(AppColors.navy, 1.5),
      errorBorder: borde(AppColors.red),
      focusedErrorBorder: borde(AppColors.red, 1.5),
    ),
  );
}
