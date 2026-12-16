import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Single app theme. Pages rely on this and inherit the user's device
/// system font rather than overriding typography with a bundled web font.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.scaffoldBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: Colors.white,
        ),
        textTheme: const TextTheme().apply(
          bodyColor: AppColors.darkText,
          displayColor: AppColors.darkText,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: AppColors.darkText,
          centerTitle: true,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.borderGray,
          thickness: 1,
          space: 1,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: const Color(0xFFFFF9FF),
            elevation: 0,
            minimumSize: const Size(double.infinity, 67),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(19),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.mutedText,
          ),
          hintStyle: TextStyle(
            fontSize: 16,
            color: AppColors.hintText,
          ),
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.borderGray),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.borderGray),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      );
}
