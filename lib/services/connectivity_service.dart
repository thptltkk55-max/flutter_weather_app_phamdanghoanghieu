import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  Future<bool> get hasConnection async {
    final results = await Connectivity().checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}
