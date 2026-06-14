# OutReady — Flutter Android Application

OutReady is an IoT-based Android application that monitors outdoor 
environmental conditions in real time and provides personalised 
guidance for physical activities.

## Features
- Live sensor data display (temperature, humidity, pressure, light)
- Activity Score algorithm (0-100)
- AI advisory powered by Gemini 2.5 Flash
- Historical data charts (weekly/monthly)
- Running routes map for Craiova
- Local push notifications for extreme conditions

## Tech Stack
- Flutter / Dart
- Firebase Realtime Database
- Cloud Firestore
- Firebase Authentication
- Google Maps SDK
- Gemini API

## Setup
1. Clone the repository
2. Add your API keys in `lib/services/ai_service.dart`
3. Configure Firebase using `firebase.json`
4. Run `flutter pub get`
5. Run `flutter run`

## Related Repository
- [ESP32 Firmware](https://github.com/mtzmarta68/outready-firmware)
