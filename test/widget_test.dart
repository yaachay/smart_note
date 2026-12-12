import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/app_process.dart';
import 'package:smart_note/core/enums/network_status.dart';
import 'package:smart_note/core/network/network_providers.dart';
import 'package:smart_note/core/storage/hive_boxes.dart';

void main() {
  late Directory hiveDirectory;
  late SharedPreferences sharedPreferences;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    sharedPreferences = await SharedPreferences.getInstance();
    await EasyLocalization.ensureInitialized();

    hiveDirectory = await Directory.systemTemp.createTemp('smart_note_test_');
    Hive.init(hiveDirectory.path);
    await Future.wait([
      Hive.openBox<dynamic>(HiveBoxes.notes),
      Hive.openBox<dynamic>(HiveBoxes.settings),
    ]);
  });

  setUp(() async {
    await sharedPreferences.clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  test('light and dark themes use their matching color palettes', () {
    expect(
      AppTheme.lightTheme.scaffoldBackgroundColor,
      AppColors.lightBackgroundColor,
    );
    expect(
      AppTheme.darkTheme.scaffoldBackgroundColor,
      AppColors.darkBackgroundColor,
    );
    expect(AppTheme.lightTheme.cardTheme.color, AppColors.lightSurfaceColor);
    expect(AppTheme.darkTheme.cardTheme.color, AppColors.darkSurfaceColor);
  });

  test('theme changes are persisted in SharedPreferences', () async {
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(themeModeProvider), ThemeMode.system);
    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.dark);

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(
      sharedPreferences.getString(themeModePreferenceKey),
      ThemeMode.dark.name,
    );

    final restoredContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
    );
    addTearDown(restoredContainer.dispose);
    expect(restoredContainer.read(themeModeProvider), ThemeMode.dark);
  });

  test(
    'selected locale is persisted and restored from SharedPreferences',
    () async {
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
      );
      addTearDown(container.dispose);

      expect(
        container.read(selectedLocaleProvider),
        AppLocalization.englishLocale,
      );
      await container
          .read(selectedLocaleProvider.notifier)
          .setLocale(AppLocalization.myanmarLocale);
      expect(
        container.read(selectedLocaleProvider),
        AppLocalization.myanmarLocale,
      );
      expect(
        sharedPreferences.getString(AppLocalization.localePreferenceKey),
        AppLocalization.myanmarLocale.languageCode,
      );

      final restoredContainer = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
      );
      addTearDown(restoredContainer.dispose);
      expect(
        restoredContainer.read(selectedLocaleProvider),
        AppLocalization.myanmarLocale,
      );
    },
  );

  testWidgets('main sections navigate between notes, editor, and settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocalization.supportedLocales,
        path: AppLocalization.translationsPath,
        fallbackLocale: AppLocalization.fallbackLocale,
        startLocale: AppLocalization.englishLocale,
        saveLocale: true,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(sharedPreferences),
            networkStatusProvider.overrideWith(
              (ref) => Stream<NetworkStatus>.value(NetworkStatus.connected),
            ),
          ],
          child: const AppProcess(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Notes'), findsOneWidget);
    expect(find.text('Online'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Create Note').first);
    await tester.pumpAndSettle();
    expect(find.text('New Note'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(AppColors.isDarkMode, isTrue);
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light').last);
    await tester.pumpAndSettle();
    expect(AppColors.isDarkMode, isFalse);
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('မြန်မာ').last);
    await tester.pumpAndSettle();

    expect(
      sharedPreferences.getString(AppLocalization.localePreferenceKey),
      AppLocalization.myanmarLocale.languageCode,
    );
    expect(
      sharedPreferences.getString(
        AppLocalization.easyLocalizationLocalePreferenceKey,
      ),
      AppLocalization.myanmarLocale.toString(),
    );
    expect(
      AppLocalization.localeForLanguageCode(
        sharedPreferences.getString(AppLocalization.localePreferenceKey),
      ),
      AppLocalization.myanmarLocale,
    );
    expect(find.text('အသွင်အပြင်'), findsOneWidget);
  });
}
