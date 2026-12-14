import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_note/app/localization/app_localization.dart';
import 'package:smart_note/features/settings/presentation/components/app_info_component.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('shows the installed app version and build number', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Smart Note',
      packageName: 'com.example.smart_note',
      version: '1.2.3',
      buildNumber: '42',
      buildSignature: '',
    );

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocalization.supportedLocales,
        path: AppLocalization.translationsPath,
        fallbackLocale: AppLocalization.fallbackLocale,
        startLocale: AppLocalization.englishLocale,
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const Scaffold(
              body: SingleChildScrollView(child: AppInfoComponent()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1.2.3 (42)'), findsOneWidget);
  });
}
