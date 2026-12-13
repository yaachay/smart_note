import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

abstract final class AppTheme {
  static final lightTheme = _createTheme(Brightness.light);
  static final darkTheme = _createTheme(Brightness.dark);

  static ThemeData _createTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final backgroundColor = isDark
        ? AppColors.darkBackgroundColor
        : AppColors.lightBackgroundColor;
    final surfaceColor = isDark
        ? AppColors.darkSurfaceColor
        : AppColors.lightSurfaceColor;
    final textPrimaryColor = isDark
        ? AppColors.darkTextPrimaryColor
        : AppColors.lightTextPrimaryColor;
    final textSecondaryColor = isDark
        ? AppColors.darkTextSecondaryColor
        : AppColors.lightTextSecondaryColor;
    final dividerColor = isDark
        ? AppColors.darkDividerColor
        : AppColors.lightDividerColor;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          surface: backgroundColor,
          onSurface: textPrimaryColor,
          onSurfaceVariant: textSecondaryColor,
          surfaceContainerLowest: backgroundColor,
          surfaceContainerLow: backgroundColor,
          surfaceContainer: surfaceColor,
          surfaceContainerHigh: surfaceColor,
          surfaceContainerHighest: surfaceColor,
          outlineVariant: dividerColor,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundColor,
      textTheme: AppTypography.textTheme.apply(
        bodyColor: textPrimaryColor,
        displayColor: textPrimaryColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: colorScheme.onSurface,
        centerTitle: false,
        titleTextStyle: AppStyles.titleMedium.semiBold.textColor(
          AppColors.primary,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(color: dividerColor),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: backgroundColor,
        modalBackgroundColor: backgroundColor,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
