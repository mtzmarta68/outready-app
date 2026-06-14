import 'package:flutter/material.dart';
import '../core/models/sensor_data.dart';
import '../services/firebase_service.dart';

enum HistoryRange { week, month }

class HistoryProvider extends ChangeNotifier {
  final _firebaseService = FirebaseService();

  List<SensorData> _history     = [];
  HistoryRange     _range       = HistoryRange.week;
  bool             _isLoading   = false;
  String?          _error;

  List<SensorData> get history   => _history;
  HistoryRange     get range     => _range;
  bool             get isLoading => _isLoading;
  String?          get error     => _error;

  // Calculeaza medie temperatura din istoric
  double get avgTemperature {
    if (_history.isEmpty) return 0;
    return _history.map((d) => d.temperature).reduce((a, b) => a + b) /
        _history.length;
  }

  // Calculeaza medie PM2.5 din istoric
  double get avgPm25 {
    if (_history.isEmpty) return 0;
    return _history.map((d) => d.pm25).reduce((a, b) => a + b) /
        _history.length;
  }

  // Calculeaza medie scor activitate din istoric
  double get avgActivityScore {
    if (_history.isEmpty) return 0;
    return _history.map((d) => d.activityScore.toDouble()).reduce((a, b) => a + b) /
        _history.length;
  }

  // Numara zilele cu conditii bune (scor >= 60)
  int get goodDaysCount =>
      _history.where((d) => d.activityScore >= 60).length;

  Future<void> loadHistory() async {
    _isLoading = true;
    _error     = null;
    notifyListeners();

    try {
      final days = _range == HistoryRange.week ? 7 : 30;
      _history   = await _firebaseService.getSensorHistoryByDays(days);
    } catch (e) {
      _error = 'Could not load history. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  void setRange(HistoryRange range) {
    if (_range == range) return;
    _range = range;
    notifyListeners();
    loadHistory();
  }
}