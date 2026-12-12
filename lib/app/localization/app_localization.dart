import 'package:flutter/material.dart';

abstract final class AppLocalization {
  static const translationsPath = 'assets/translations';
  static const localePreferenceKey = 'app_locale';
  static const easyLocalizationLocalePreferenceKey = 'locale';
  static const englishLocale = Locale('en', 'US');
  static const myanmarLocale = Locale('my', 'MM');
  static const fallbackLocale = englishLocale;
  static const supportedLocales = [englishLocale, myanmarLocale];

  static Locale localeForLanguageCode(String? languageCode) =>
      supportedLocales.firstWhere(
        (locale) => locale.languageCode == languageCode,
        orElse: () => fallbackLocale,
      );
}
