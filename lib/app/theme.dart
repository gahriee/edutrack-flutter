import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const primary      = Color(0xFF2563EB);
  static const primaryDark  = Color(0xFF3B82F6);
  static const secondary    = Color(0xFF0EA5E9);
  static const secondaryDark= Color(0xFF38BDF8);

  // Backgrounds
  static const background      = Color(0xFFF1F5F9);
  static const backgroundDark  = Color(0xFF0F172A);
  static const surface         = Color(0xFFFFFFFF);
  static const surfaceDark     = Color(0xFF1E293B);

  // Text
  static const textPrimary     = Color(0xFF0F172A);
  static const textPrimaryDark = Color(0xFFF1F5F9);
  static const textSecondary   = Color(0xFF64748B);

  // Borders
  static const outline         = Color(0xFFCBD5E1);
  static const outlineDark     = Color(0xFF334155);

  // Attendance status
  static const present = Color(0xFF16A34A);
  static const absent  = Color(0xFFDC2626);
  static const late    = Color(0xFFD97706);

  // Semantic
  static const error   = Color(0xFFDC2626);
  static const success = Color(0xFF16A34A);
}

final lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.light(
    primary:       AppColors.primary,
    onPrimary:     Colors.white,
    secondary:     AppColors.secondary,
    surface:       AppColors.surface,
    error:         AppColors.error,
    outline:       AppColors.outline,
  ).copyWith(
    surfaceContainerHighest: AppColors.background,
  ),
  scaffoldBackgroundColor: AppColors.background,
  appBarTheme: const AppBarTheme(
    backgroundColor:  AppColors.surface,
    foregroundColor:  AppColors.textPrimary,
    elevation: 0,
    scrolledUnderElevation: 1,
  ),
  cardTheme: CardThemeData(
    color: AppColors.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.outline),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor:      AppColors.surface,
    selectedItemColor:    AppColors.primary,
    unselectedItemColor:  AppColors.textSecondary,
    elevation: 0,
  ),
  segmentedButtonTheme: SegmentedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.primary;
        return AppColors.surface;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return AppColors.textSecondary;
      }),
    ),
  ),
);

final darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.dark(
    primary:       AppColors.primaryDark,
    onPrimary:     Colors.white,
    secondary:     AppColors.secondaryDark,
    surface:       AppColors.surfaceDark,
    error:         Color(0xFFF87171),
    outline:       AppColors.outlineDark,
  ).copyWith(
    surfaceContainerHighest: AppColors.backgroundDark,
  ),
  scaffoldBackgroundColor: AppColors.backgroundDark,
  appBarTheme: const AppBarTheme(
    backgroundColor:  AppColors.surfaceDark,
    foregroundColor:  AppColors.textPrimaryDark,
    elevation: 0,
    scrolledUnderElevation: 1,
  ),
  cardTheme: CardThemeData(
    color: AppColors.surfaceDark,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.outlineDark),
    ),
  ),

  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor:      AppColors.surfaceDark,
    selectedItemColor:    AppColors.primaryDark,
    unselectedItemColor:  AppColors.textSecondary,
    elevation: 0,
  ),
);
