import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/core/core.dart';

final connectivityServiceProvider = Provider<NetworkService>(
  (ref) => NetworkService(),
);

final networkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfo(ref.watch(connectivityServiceProvider)),
);

final networkStatusProvider = StreamProvider<NetworkStatus>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);
  yield await service.status;
  yield* service.onConnectivityChanged;
});
