import 'package:smart_note/core/core.dart';

class NetworkInfo {
  const NetworkInfo(this._connectivityService);

  final NetworkService _connectivityService;

  Future<NetworkStatus> get status => _connectivityService.status;
}
