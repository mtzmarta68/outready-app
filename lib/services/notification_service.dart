import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/models/sensor_data.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();


  static const double PM25_LIMIT      = 35.0;
  static const double TEMP_HOT_LIMIT  = 35.0;
  static const double TEMP_COLD_LIMIT = 0.0;
  static const int    SCORE_IDEAL     = 80;


  static const int ID_PM25      = 1;
  static const int ID_TEMP_HOT  = 2;
  static const int ID_TEMP_COLD = 3;
  static const int ID_IDEAL     = 4;

  bool _pm25AlertSent     = false;
  bool _tempHotAlertSent  = false;
  bool _tempColdAlertSent = false;
  bool _idealAlertSent    = false;

 Future<void> initialize() async {
    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: android);

    await _plugin.initialize(settings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
  }

  void checkAndNotify(SensorData data) {
    _checkPm25(data.pm25);
    _checkTemperature(data.temperature);
    _checkIdealConditions(data.activityScore);
  }

  void _checkPm25(double pm25) {
    if (pm25 > PM25_LIMIT && !_pm25AlertSent) {
      _sendNotification(
        id:    ID_PM25,
        title: '⚠️ Air Quality Alert',
        body:  'PM2.5 has reached ${pm25.toStringAsFixed(1)} µg/m³ — '
               'outdoor activity not recommended.',
      );
      _pm25AlertSent = true;
    } else if (pm25 <= PM25_LIMIT && _pm25AlertSent) {
      _pm25AlertSent = false;
      _plugin.cancel(ID_PM25);
    }
  }

  void _checkTemperature(double temp) {
    if (temp > TEMP_HOT_LIMIT && !_tempHotAlertSent) {
      _sendNotification(
        id:    ID_TEMP_HOT,
        title: '🌡️ Extreme Heat Alert',
        body:  'Temperature is ${temp.toStringAsFixed(1)}°C — '
               'risk of heat stroke. Stay hydrated!',
      );
      _tempHotAlertSent = true;
    } else if (temp <= TEMP_HOT_LIMIT && _tempHotAlertSent) {
      _tempHotAlertSent = false;
      _plugin.cancel(ID_TEMP_HOT);
    }

    if (temp < TEMP_COLD_LIMIT && !_tempColdAlertSent) {
      _sendNotification(
        id:    ID_TEMP_COLD,
        title: '🥶 Extreme Cold Alert',
        body:  'Temperature is ${temp.toStringAsFixed(1)}°C — '
               'risk of hypothermia. Dress warmly!',
      );
      _tempColdAlertSent = true;
    } else if (temp >= TEMP_COLD_LIMIT && _tempColdAlertSent) {
      _tempColdAlertSent = false;
      _plugin.cancel(ID_TEMP_COLD);
    }
  }

  void _checkIdealConditions(int score) {
    if (score >= SCORE_IDEAL && !_idealAlertSent) {
      _sendNotification(
        id:    ID_IDEAL,
        title: '🏃 Perfect conditions for running!',
        body:  'Activity score is $score/100 — ideal time to go outside!',
      );
      _idealAlertSent = true;
    } else if (score < SCORE_IDEAL && _idealAlertSent) {
      _idealAlertSent = false;
      _plugin.cancel(ID_IDEAL);
    }
  }

  Future<void> _sendNotification({
    required int    id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'outready_alerts',
      'OutReady Alerts',
      channelDescription: 'Alerts for outdoor conditions',
      importance:         Importance.high,
      priority:           Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _plugin.show(
      id,
      title,
      body,
      details,
    );
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}