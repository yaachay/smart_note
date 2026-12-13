import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/localization/app_localization.dart';
import 'app/providers/app_providers.dart';
import 'app_process.dart';
import 'core/firebase/firebase.dart';
import 'core/storage/hive_initializer.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  await _syncEasyLocalizationLocale(preferences);
  await EasyLocalization.ensureInitialized();
  if (FirebaseInitializer.isSupported) {
    await FirebaseInitializer.initialize();
  }
  await HiveInitializer.initialize();

  final startLocale = AppLocalization.localeForLanguageCode(
    preferences.getString(AppLocalization.localePreferenceKey),
  );

  runApp(
    EasyLocalization(
      supportedLocales: AppLocalization.supportedLocales,
      path: AppLocalization.translationsPath,
      fallbackLocale: AppLocalization.fallbackLocale,
      startLocale: startLocale,
      saveLocale: true,
      child: ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const AppProcess(),
      ),
    ),
  );
}

Future<void> _syncEasyLocalizationLocale(SharedPreferences preferences) async {
  final languageCode = preferences.getString(
    AppLocalization.localePreferenceKey,
  );
  if (languageCode == null) return;

  final locale = AppLocalization.localeForLanguageCode(languageCode);
  final saved = await preferences.setString(
    AppLocalization.easyLocalizationLocalePreferenceKey,
    locale.toString(),
  );
  if (!saved) {
    throw StateError('Failed to restore the saved language.');
  }
}
