import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/models/sensor_data.dart';
import '../core/models/user_profile.dart';

class AiService {
  static const _apiKey = 'YOUR_GEMINI_API_KEY';
  static const _apiUrl =
    'https://generativelanguage.googleapis.com/v1beta/models/'
    'gemini-2.5-flash:generateContent';

  String _buildSystemPrompt(
    SensorData?  sensorData,
    UserProfile? userProfile,
  ) {
    final sensorContext = sensorData == null
        ? 'No sensor data available at the moment.'
        : '''
Current outdoor conditions (live sensor data):
- Temperature: ${sensorData.temperature.toStringAsFixed(1)}°C
- Humidity: ${sensorData.humidity.toStringAsFixed(1)}%
- Pressure: ${sensorData.pressure.toStringAsFixed(1)} hPa
- Light level: ${sensorData.lightLux.toStringAsFixed(0)} lux
- PM2.5 (air quality): ${sensorData.pm25.toStringAsFixed(1)} µg/m³
- Air quality: ${sensorData.airQualityLabel}
- Activity score: ${sensorData.activityScore}/100
- General recommendation: ${sensorData.activityRecommendation}
''';

    final profileContext =
        userProfile?.aiContext ?? 'No user profile available.';

    return '''
You are OutReady's AI Advisor — a friendly, knowledgeable assistant
that helps users decide if outdoor conditions are suitable for
running, walking, cycling, or other outdoor activities.

$sensorContext

$profileContext

Guidelines:
- Always base your advice on the current sensor data provided above.
- Consider the user health conditions when giving advice.
- Be concise, friendly and encouraging.
- If conditions are poor, suggest alternative activities (walk,
  indoor workout, stretching).
- If the user mentions a personal health situation (cold, injury,
  pregnancy), factor that into your advice.
- Never give medical diagnoses — suggest consulting a doctor
  for serious health concerns.
- Keep responses under 150 words unless the user asks for details.
''';
  }

  Future<String> sendMessage({
    required String                    userMessage,
    required List<Map<String, String>> conversationHistory,
    SensorData?                        sensorData,
    UserProfile?                       userProfile,
  }) async {
    try {
      // Construieste istoricul conversatiei in formatul Gemini
      final contents = <Map<String, dynamic>>[];

      // Adauga istoricul anterior
      for (final msg in conversationHistory) {
        contents.add({
          'role':  msg['role'] == 'assistant' ? 'model' : 'user',
          'parts': [{'text': msg['content']}],
        });
      }

      // Adauga mesajul curent al utilizatorului
      contents.add({
        'role':  'user',
        'parts': [{'text': userMessage}],
      });

      final response = await http.post(
        Uri.parse('$_apiUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'system_instruction': {
            'parts': [{'text': _buildSystemPrompt(sensorData, userProfile)}],
          },
          'contents':           contents,
          'generationConfig': {
            'maxOutputTokens': 512,
            'temperature':     0.7,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text']
            as String;
      } else {
        return 'Error ${response.statusCode}: ${response.body}';
      }
    } catch (e) {
      return 'Connection error: $e';
    }
  }
}