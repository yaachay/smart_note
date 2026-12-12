import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_note/app/localization/app_localization.dart';
import 'package:smart_note/features/editor/presentation/editor_page.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> pumpEditor(WidgetTester tester) async {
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
            localizationsDelegates: [
              ...context.localizationDelegates,
              FlutterQuillLocalizations.delegate,
            ],
            home: const ProviderScope(child: EditorPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('editor supports read-only mode and document search', (
    tester,
  ) async {
    await pumpEditor(tester);

    expect(
      tester.widget<QuillEditor>(find.byType(QuillEditor)).controller.readOnly,
      isFalse,
    );
    expect(find.byType(QuillSimpleToolbar), findsOneWidget);

    await tester.tap(find.byIcon(Icons.lock_outline));
    await tester.pumpAndSettle();

    expect(
      tester.widget<QuillEditor>(find.byType(QuillEditor)).controller.readOnly,
      isTrue,
    );
    expect(find.byTooltip('Enable editing'), findsOneWidget);
    expect(find.byType(QuillSimpleToolbar), findsNothing);

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();

    expect(
      tester.widget<QuillEditor>(find.byType(QuillEditor)).controller.readOnly,
      isFalse,
    );
    expect(find.byType(QuillSimpleToolbar), findsOneWidget);

    final appBarActions = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(IconButton),
    );
    expect(appBarActions, findsNWidgets(4));
    await tester.tap(appBarActions.at(1));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
