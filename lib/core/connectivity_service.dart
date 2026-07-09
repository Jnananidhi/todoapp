import 'package:connectivity_plus/connectivity_plus.dart';

// Small helper that tells the app whether the device is online.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  bool _hasConnection(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  Future<bool> get isOnline async =>
      _hasConnection(await _connectivity.checkConnectivity());

  Stream<bool> get onStatusChange =>
      _connectivity.onConnectivityChanged.map(_hasConnection);
}
