class SensorData {
  final double temperature;
  final double humidity;
  final double pressure;
  final double lightLux;
  final double pm25;
  final DateTime timestamp;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.pressure,
    required this.lightLux,
    required this.pm25,
    required this.timestamp,
  });

  // Construieste un SensorData din JSON-ul primit de la ESP32
  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      temperature: (json['temperature'] as num).toDouble(),
      humidity:    (json['humidity'] as num).toDouble(),
      pressure:    (json['pressure'] as num).toDouble(),
      lightLux:    (json['light_lux'] as num).toDouble(),
      pm25:        (json['pm25'] as num).toDouble(),
      timestamp:   DateTime.now(),
    );
  }

  // Converteste la Map pentru salvare in Firestore
  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'humidity':    humidity,
      'pressure':    pressure,
      'light_lux':   lightLux,
      'pm25':        pm25,
      'timestamp':   timestamp.toIso8601String(),
    };
  }

  // Calculates the overall activity score (0 - 100)
  int get activityScore {
    int score = 100;

    // Ideal temperature for running is between 10°C and 25°C
    if (temperature < 5 || temperature > 35) {
      score -= 30;
    } else if (temperature < 10 || temperature > 25) {
      score -= 15;
    }

    // Ideal humidity: below 70%
    if (humidity > 85) {
      score -= 20;
    } else if (humidity > 70) {
      score -= 10;
    }

    // PM2.5 — air quality is best when PM2.5 is below 12 µg/m³
    if (pm25 > 55) {
      score -= 40;
    } else if (pm25 > 35) {
      score -= 20;
    } else if (pm25 > 12) {
      score -= 10;
    }

    // Light level — ideal for running is above 1000 lux
    if (lightLux < 100) {
      score -= 10;
    }

    return score.clamp(0, 100);
  }

  // Returneaza eticheta calitatii aerului bazata pe PM2.5
  String get airQualityLabel {
    if (pm25 <= 12)  return 'Good';
    if (pm25 <= 35)  return 'Moderate';
    if (pm25 <= 55)  return 'Unhealthy for sensitive groups';
    if (pm25 <= 150) return 'Unhealthy';
    return 'Hazardous';
  }

  // Returneaza recomandarea generala bazata pe scor
  String get activityRecommendation {
    final score = activityScore;
    if (score >= 80) return 'Great conditions for running!';
    if (score >= 60) return 'Good for a light jog or walk.';
    if (score >= 40) return 'Consider a short walk instead.';
    return 'Better to stay indoors today.';
  }
}