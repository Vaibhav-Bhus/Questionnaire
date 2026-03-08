import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// A lightweight GetX service that checks device network connectivity.
///
/// Uses [connectivity_plus] to determine if an active data connection exists.
class NetworkService extends GetxService {
  final Connectivity _connectivity = Connectivity();

  /// Returns `true` if the device currently has any active network connection.
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    // A list is returned; check that it's not only 'none'.
    return result.isNotEmpty &&
        !result.every((r) => r == ConnectivityResult.none);
  }
}
