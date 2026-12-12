import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'app_providers.dart';
import '../localization/app_localization.dart';

class AppLocaleOption {
  const AppLocaleOption({required this.locale, required this.labelKey});

  final Locale locale;
  final String labelKey;
}

final supportedLocaleOptionsProvider = Provider<List<AppLocaleOption>>(
  (ref) => const [
    AppLocaleOption(locale: AppLocalization.englishLocale, labelKey: 'english'),
    AppLocaleOption(locale: AppLocalization.myanmarLocale, labelKey: 'myanmar'),
  ],
);

final selectedLocaleProvider = NotifierProvider<SelectedLocaleNotifier, Locale>(
  SelectedLocaleNotifier.new,
);

class SelectedLocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => AppLocalization.localeForLanguageCode(
    ref
        .watch(sharedPreferencesProvider)
        .getString(AppLocalization.localePreferenceKey),
  );

  Future<void> setLocale(Locale locale) async {
    if (!AppLocalization.supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale.');
    }

    final saved = await ref
        .read(sharedPreferencesProvider)
        .setString(AppLocalization.localePreferenceKey, locale.languageCode);
    if (!saved) {
      throw StateError('Failed to save the selected language.');
    }
    state = locale;
  }
}
