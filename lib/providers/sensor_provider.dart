import 'dart:async';
import 'package:flutter/material.dart';
import '../core/models/sensor_data.dart';
import '../services/realtime_service.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class DemoScenario {
  final String name;
  final String description;
  final SensorData data;

  const DemoScenario({
    required this.name,
    required this.description,
    required this.data,
  });
}

final List<DemoScenario> demoScenarios = [
  DemoScenario(
    name:        'Perfect running conditions',
    description: 'Clear sky, ideal temperature, excellent air quality',
    data: SensorData(
      temperature: 16.5,
      humidity:    52.0,
      pressure:    1018.0,
      lightLux:    42000,
      pm25:        5.2,
      timestamp:   DateTime.now(),
    ),
  ),
  DemoScenario(
    name:        'Moderate conditions',
    description: 'Slightly warm and humid, acceptable air quality',
    data: SensorData(
      temperature: 27.0,
      humidity:    74.0,
      pressure:    1008.0,
      lightLux:    15000,
      pm25:        22.5,
      timestamp:   DateTime.now(),
    ),
  ),
  DemoScenario(
    name:        'High air pollution',
    description: 'Dangerous PM2.5 levels — outdoor activity not recommended',
    data: SensorData(
      temperature: 22.0,
      humidity:    60.0,
      pressure:    1010.0,
      lightLux:    8000,
      pm25:        98.0,
      timestamp:   DateTime.now(),
    ),
  ),
  DemoScenario(
    name:        'Extreme heat',
    description: 'Dangerously high temperature — risk of heat stroke',
    data: SensorData(
      temperature: 38.5,
      humidity:    82.0,
      pressure:    1005.0,
      lightLux:    75000,
      pm25:        18.0,
      timestamp:   DateTime.now(),
    ),
  ),
  DemoScenario(
    name:        'Extreme cold',
    description: 'Very low temperature — risk of hypothermia',
    data: SensorData(
      temperature: -8.0,
      humidity:    88.0,
      pressure:    1025.0,
      lightLux:    5000,
      pm25:        12.0,
      timestamp:   DateTime.now(),
    ),
  ),
  DemoScenario(
    name:        'Storm approaching',
    description: 'Rapidly dropping pressure — storm incoming',
    data: SensorData(
      temperature: 19.0,
      humidity:    95.0,
      pressure:    978.0,
      lightLux:    800,
      pm25:        14.0,
      timestamp:   DateTime.now(),
    ),
  ),
  DemoScenario(
    name:        'Dense fog',
    description: 'Very low visibility — not safe for outdoor running',
    data: SensorData(
      temperature: 8.0,
      humidity:    99.0,
      pressure:    1012.0,
      lightLux:    120,
      pm25:        35.0,
      timestamp:   DateTime.now(),
    ),
  ),
];

class SensorProvider extends ChangeNotifier {
  final _realtimeService = RealtimeService();
  final _firebaseService = FirebaseService();

  SensorData?         _latestData;
  ConnectionStatus    _status = ConnectionStatus.disconnected;
  StreamSubscription? _sensorSub;
  StreamSubscription? _statusSub;
  Timer?              _demoTimer;
  bool                _isDemoMode = false;

  int _readingCount = 0;
  static const _saveEvery = 10;

  SensorData?      get latestData  => _latestData;
  ConnectionStatus get status      => _status;
  bool             get isConnected => _status == ConnectionStatus.connected;
  bool             get isDemoMode  => _isDemoMode;

  String get statusLabel {
    if (_isDemoMode) return 'Demo mode';
    switch (_status) {
      case ConnectionStatus.connected:    return 'Connected';
      case ConnectionStatus.connecting:   return 'Connecting...';
      case ConnectionStatus.disconnected: return 'Disconnected';
    }
  }

  Future<void> initFromSaved() async {
    stopDemoMode();
    _cancelSubscriptions();
    _startListening();
    await _realtimeService.connect();
  }

  void init(String esp32Ip) {
    initFromSaved();
  }

  void _cancelSubscriptions() {
    _sensorSub?.cancel();
    _statusSub?.cancel();
  }

  void _startListening() {
    _sensorSub = _realtimeService.sensorStream.listen((data) {
      _latestData = data;
      notifyListeners();
      _maybeSaveToFirestore(data);
      NotificationService().checkAndNotify(data);
    });

    _statusSub = _realtimeService.statusStream.listen((status) {
      _status = status;
      notifyListeners();
    });
  }

  void _maybeSaveToFirestore(SensorData data) {
    _readingCount++;
    if (_readingCount % _saveEvery == 0) {
      _firebaseService.saveSensorReading(data);
    }
  }

  void reconnect() {
    if (_isDemoMode) return;
    _realtimeService.disconnect();
    Future.delayed(
      const Duration(seconds: 1),
      () => _realtimeService.connect(),
    );
  }

  void startDemoMode(DemoScenario scenario) {
    stopDemoMode();
    _isDemoMode = true;
    _status     = ConnectionStatus.connected;
    _latestData = scenario.data;
    notifyListeners();

    _demoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final base = scenario.data;
      _latestData = SensorData(
        temperature: base.temperature + (DateTime.now().second % 5 - 2) * 0.1,
        humidity:    base.humidity    + (DateTime.now().second % 3 - 1) * 0.3,
        pressure:    base.pressure    + (DateTime.now().second % 4 - 2) * 0.1,
        lightLux:    base.lightLux    + (DateTime.now().second % 6 - 3) * 50,
        pm25:        base.pm25        + (DateTime.now().second % 3 - 1) * 0.2,
        timestamp:   DateTime.now(),
      );
      notifyListeners();
    });
  }

  void stopDemoMode() {
    _demoTimer?.cancel();
    _demoTimer  = null;
    _isDemoMode = false;
    _latestData = null;
    _status     = ConnectionStatus.disconnected;
    notifyListeners();
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    _statusSub?.cancel();
    _demoTimer?.cancel();
    _realtimeService.dispose();
    super.dispose();
  }
}