import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/enums/network_status.dart';
import 'package:smart_note/overlay_layer.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('network overlay shows only after a status change', (
    tester,
  ) async {
    final networkStatus = ValueNotifier(NetworkStatus.disconnected);
    final rebuild = ValueNotifier(0);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocalization.supportedLocales,
        path: AppLocalization.translationsPath,
        fallbackLocale: AppLocalization.fallbackLocale,
        startLocale: AppLocalization.englishLocale,
        saveLocale: false,
        child: Builder(
          builder: (context) => ProviderScope(
            child: MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: ValueListenableBuilder<int>(
                valueListenable: rebuild,
                builder: (context, _, _) =>
                    ValueListenableBuilder<NetworkStatus>(
                      valueListenable: networkStatus,
                      builder: (context, status, _) => OverlayLayer(
                        networkStatus: AsyncData(status),
                        child: const SizedBox.shrink(),
                      ),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wifi_off), findsNothing);

    networkStatus.value = NetworkStatus.connected;
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wifi), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    rebuild.value++;
    await tester.pump();
    expect(find.byIcon(Icons.wifi), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wifi), findsNothing);

    networkStatus.dispose();
    rebuild.dispose();
  });
}
