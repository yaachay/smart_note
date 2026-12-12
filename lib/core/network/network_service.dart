import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:smart_note/core/core.dart';

class NetworkService {
  NetworkService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<NetworkStatus> get status async {
    final isConnected = _hasNetwork(await _connectivity.checkConnectivity());
    return isConnected ? NetworkStatus.connected : NetworkStatus.disconnected;
  }

  Stream<NetworkStatus> get onConnectivityChanged => _connectivity
      .onConnectivityChanged
      .map(_hasNetwork)
      .distinct()
      .map(
        (isConnected) =>
            isConnected ? NetworkStatus.connected : NetworkStatus.disconnected,
      );

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
