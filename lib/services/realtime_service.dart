import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../core/models/sensor_data.dart';

enum ConnectionStatus { disconnected, connecting, connected }

class RealtimeService {
  final _db   = FirebaseDatabase.instance;
  final _auth = FirebaseAuth.instance;

  StreamSubscription? _dbSub;

  final _sensorController = StreamController<SensorData>.broadcast();
  final _statusController = StreamController<ConnectionStatus>.broadcast();

  Stream<SensorData>       get sensorStream => _sensorController.stream;
  Stream<ConnectionStatus> get statusStream  => _statusController.stream;

  Future<void> connect() async {
    _statusController.add(ConnectionStatus.connecting);

    // Asteapta autentificarea daca e nevoie
    final user = _auth.currentUser;
    if (user == null) {
      print('[RTDB] Nu exista utilizator autentificat');
      _statusController.add(ConnectionStatus.disconnected);
      return;
    }

    final ref = _db.ref('sensor_data/latest');

    _dbSub = ref.onValue.listen(
      (event) {
        final data = event.snapshot.value;
        if (data == null) {
          print('[RTDB] Nu exista date inca');
          return;
        }

        try {
          final map = Map<String, dynamic>.from(data as Map);
          final sensorData = SensorData.fromJson(map);
          _sensorController.add(sensorData);
          _statusController.add(ConnectionStatus.connected);
        } catch (e) {
          print('[RTDB] Eroare parsare: $e');
        }
      },
      onError: (e) {
        print('[RTDB] Eroare stream: $e');
        _statusController.add(ConnectionStatus.disconnected);
      },
    );

    _statusController.add(ConnectionStatus.connected);
  }

  void disconnect() {
    _dbSub?.cancel();
    _dbSub = null;
    _statusController.add(ConnectionStatus.disconnected);
  }

  void dispose() {
    disconnect();
    _sensorController.close();
    _statusController.close();
  }
}