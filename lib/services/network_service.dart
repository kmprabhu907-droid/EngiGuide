import 'package:flutter/material.dart';

enum NetworkStatus { online, offline, reconnecting }

class NetworkService with ChangeNotifier {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  NetworkStatus _status = NetworkStatus.online;
  NetworkStatus get status => _status;
  bool get isOnline => _status == NetworkStatus.online;

  void updateStatus(NetworkStatus newStatus) {
    if (_status != newStatus) {
      _status = newStatus;
      notifyListeners();
    }
  }
}
