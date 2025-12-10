

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

enum ConnectivityStatus { online, offline }

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<ConnectivityStatus> _statusController =
      StreamController<ConnectivityStatus>.broadcast();

  
  
  ConnectivityStatus _lastStatus = ConnectivityStatus.online;

  Stream<ConnectivityStatus> get status => _statusController.stream;

  
  ConnectivityStatus get lastKnownStatus => _lastStatus;

  ConnectivityService() {
    _connectivity.onConnectivityChanged.listen(_updateStatus);
    checkInitialStatus();
  }

  Future<void> checkInitialStatus() async {
    final result = await _connectivity.checkConnectivity();
    _updateStatus(result);
  }

  void _updateStatus(List<ConnectivityResult> resultList) {
    bool isOnline = resultList.contains(ConnectivityResult.mobile) ||
        resultList.contains(ConnectivityResult.wifi) ||
        resultList.contains(ConnectivityResult.ethernet);

    final currentStatus =
        isOnline ? ConnectivityStatus.online : ConnectivityStatus.offline;

    
    _lastStatus = currentStatus;

    _statusController.add(currentStatus);
  }

  void dispose() {
    _statusController.close();
  }
}
