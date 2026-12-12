import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF023E8A);
  static const Color primaryContainer = Color(0xFFD7E7FF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFFDB4437);
  static const Color accent = Color(0xFFF4B400);

  static const Color success = Color(0xFF34A853);
  static const Color warning = Color(0xFFFBBC04);
  static const Color error = Color(0xFFEA4335);
  static const Color info = primary;

  static const Color _backgroundLight = Color(0xFFF1F3F4);
  static const Color _textPrimaryLight = Color(0xFF202124);
  static const Color _textSecondaryLight = Color(0xFF5F6368);
  static const Color _textHintLight = Color(0xFF9AA0A6);
  static const Color _cardBgColorLight = Color(0xFFFFFFFF);
  static const Color _dividerLight = Color(0xFFE0E3E7);
  static const Color _shimmerBaseColorLight = Color(0xFFE0E0E0);
  static const Color _shimmerHighlightColorLight = Color(0xFFF5F5F5);

  static const Color _backgroundDark = Color(0xFF121212);
  static const Color _surfaceDark = Color(0xFF1E1E1E);
  static const Color _textPrimaryDark = Color(0xFFF1F3F4);
  static const Color _textSecondaryDark = Color(0xFFBDC1C6);
  static const Color _textHintDark = Color(0xFF9AA0A6);
  static const Color _cardBgDark = Color(0xFF1E1E1E);
  static const Color _dividerDark = Color(0xFF3C4043);
  static const Color _shimmerBaseDark = Color(0xFF2A2A2A);
  static const Color _shimmerHighlightDark = Color(0xFF3A3A3A);

  static const Color lightBackgroundColor = _backgroundLight;
  static const Color darkBackgroundColor = _backgroundDark;
  static const Color lightSurfaceColor = _cardBgColorLight;
  static const Color darkSurfaceColor = _surfaceDark;
  static const Color lightTextPrimaryColor = _textPrimaryLight;
  static const Color darkTextPrimaryColor = _textPrimaryDark;
  static const Color lightTextSecondaryColor = _textSecondaryLight;
  static const Color darkTextSecondaryColor = _textSecondaryDark;
  static const Color lightDividerColor = _dividerLight;
  static const Color darkDividerColor = _dividerDark;

  static final ValueNotifier<Brightness> brightnessNotifier = ValueNotifier(
    WidgetsBinding.instance.platformDispatcher.platformBrightness,
  );

  static bool get isDarkMode => brightnessNotifier.value == Brightness.dark;

  static set isDarkMode(bool value) {
    brightnessNotifier.value = value ? Brightness.dark : Brightness.light;
  }

  static Color get backgroundColor =>
      isDarkMode ? _backgroundDark : _backgroundLight;

  static Color get textPrimaryColor =>
      isDarkMode ? _textPrimaryDark : _textPrimaryLight;

  static Color get textSecondaryColor =>
      isDarkMode ? _textSecondaryDark : _textSecondaryLight;

  static Color get textHintColor => isDarkMode ? _textHintDark : _textHintLight;

  static Color get cardColor => isDarkMode ? _cardBgDark : _cardBgColorLight;

  static Color get surfaceColor =>
      isDarkMode ? _surfaceDark : _cardBgColorLight;

  static Color get dividerColor => isDarkMode ? _dividerDark : _dividerLight;

  static Color get shimmerBaseColor =>
      isDarkMode ? _shimmerBaseDark : _shimmerBaseColorLight;

  static Color get shimmerHighlightColor =>
      isDarkMode ? _shimmerHighlightDark : _shimmerHighlightColorLight;
}
