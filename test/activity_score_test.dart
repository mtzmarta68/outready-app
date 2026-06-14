import 'package:flutter_test/flutter_test.dart';
import 'package:outready/core/models/sensor_data.dart';

void main() {
  group('Activity Score Algorithm', () {

    test('Rand 1 - Conditii ideale - scor 100', () {
      final data = SensorData(
        temperature: 15,
        humidity: 50,
        pressure: 1013,
        lightLux: 5000,
        pm25: 5,
        timestamp: DateTime.now(),
      );
      expect(data.activityScore, equals(100));
    });

    test('Rand 2 - Temperatura ridicata - scor 70', () {
      final data = SensorData(
        temperature: 36,
        humidity: 50,
        pressure: 1013,
        lightLux: 5000,
        pm25: 5,
        timestamp: DateTime.now(),
      );
      expect(data.activityScore, equals(70));
    });

    test('Rand 3 - Umiditate ridicata - scor 80', () {
      final data = SensorData(
        temperature: 15,
        humidity: 90,
        pressure: 1013,
        lightLux: 5000,
        pm25: 5,
        timestamp: DateTime.now(),
      );
      expect(data.activityScore, equals(80));
    });

    test('Rand 4 - PM2.5 ridicat - scor 60', () {
      final data = SensorData(
        temperature: 15,
        humidity: 50,
        pressure: 1013,
        lightLux: 5000,
        pm25: 60,
        timestamp: DateTime.now(),
      );
      expect(data.activityScore, equals(60));
    });

    test('Rand 5 - Toate conditiile adverse - scor 0', () {
      final data = SensorData(
        temperature: 36,
        humidity: 90,
        pressure: 1013,
        lightLux: 50,
        pm25: 60,
        timestamp: DateTime.now(),
      );
      expect(data.activityScore, equals(0));
    });

  });
}