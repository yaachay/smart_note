import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/enums/network_status.dart';
import 'package:smart_note/core/enums/sync_status.dart';
import 'package:smart_note/core/network/network_providers.dart';
import 'package:smart_note/core/synchronization/synchronization_service.dart';
import 'package:smart_note/overlay_layer.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('overlays handle status changes, errors, and timeouts', (
    tester,
  ) async {
    final networkChanges = StreamController<NetworkStatus>();
    final rebuild = ValueNotifier(0);
    final container = _createContainer(networkChanges);

    await tester.pumpWidget(_localizedApp(container, rebuild));
    await tester.pump();
    await tester.pump();
    expect(
      container.read(networkStatusProvider).asData?.value,
      NetworkStatus.disconnected,
    );
    expect(find.byIcon(Icons.wifi_off), findsNothing);

    networkChanges.add(NetworkStatus.connected);
    await tester.pump();
    await tester.pump();
    rebuild.value++;
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      container.read(networkStatusProvider).asData?.value,
      NetworkStatus.connected,
    );
    expect(find.byIcon(Icons.wifi), findsOneWidget);

    networkChanges.addError(StateError('Temporary network status error'));
    await tester.pump();
    rebuild.value++;
    await tester.pump();
    expect(find.byIcon(Icons.wifi), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.wifi), findsNothing);

    final syncNotifier =
        container.read(syncStatusProvider.notifier) as _TestSyncStatusNotifier;
    syncNotifier.setStatus(SyncStatus.syncing);
    await tester.pump();
    rebuild.value++;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.sync), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    expect(find.byIcon(Icons.sync), findsOneWidget);

    syncNotifier.setStatus(SyncStatus.synced);
    await tester.pump();
    rebuild.value++;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.cloud_done), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.cloud_done), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    unawaited(networkChanges.close());
    rebuild.dispose();
  });
}

ProviderContainer _createContainer(
  StreamController<NetworkStatus> networkChanges,
) {
  networkChanges.add(NetworkStatus.disconnected);
  return ProviderContainer(
    overrides: [
      networkStatusProvider.overrideWith((ref) => networkChanges.stream),
      syncStatusProvider.overrideWith(_TestSyncStatusNotifier.new),
    ],
  );
}

Widget _localizedApp(ProviderContainer container, ValueNotifier<int> rebuild) {
  return EasyLocalization(
    supportedLocales: AppLocalization.supportedLocales,
    path: AppLocalization.translationsPath,
    fallbackLocale: AppLocalization.fallbackLocale,
    startLocale: AppLocalization.englishLocale,
    saveLocale: false,
    child: Builder(
      builder: (context) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: ValueListenableBuilder<int>(
            valueListenable: rebuild,
            builder: (context, value, _) =>
                OverlayLayer(context, Text('$value')),
          ),
        ),
      ),
    ),
  );
}

class _TestSyncStatusNotifier extends SyncStatusNotifier {
  @override
  SyncStatus build() => SyncStatus.idle;

  void setStatus(SyncStatus status) => state = status;
}
