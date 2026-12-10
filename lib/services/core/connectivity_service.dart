import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  static ConnectivityService get instance => _instance;
  
  ConnectivityService._internal();

  final _connectivity = Connectivity();
  final _checker = InternetConnection();

  bool _isOnline = true;
  bool get isOnline => _isOnline;
  Timer? _offlineTimer;

  final _connectionChangeController = StreamController<bool>.broadcast();
  Stream<bool> get connectionChangeStream => _connectionChangeController.stream;

  Future<void> initialize() async {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _checkInternet();
    });
    
    _checker.onStatusChange.listen((InternetStatus status) {
      _isOnline = status == InternetStatus.connected;
      _connectionChangeController.add(_isOnline);
    });

    await _checkInternet();
  }

  Future<bool> _checkInternet() async {
    final hasInternet = await _checker.hasInternetAccess;
    if (hasInternet) {
      _offlineTimer?.cancel();
      if (!_isOnline) {
        _isOnline = true;
        _connectionChangeController.add(true);
      }
    } else {
      if (_isOnline && (_offlineTimer == null || !_offlineTimer!.isActive)) {
        _offlineTimer = Timer(const Duration(seconds: 3), () {
          _isOnline = false;
          _connectionChangeController.add(false);
        });
      }
    }
    return _isOnline;
  }
}
