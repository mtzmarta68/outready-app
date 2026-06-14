import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/models/sensor_data.dart';

enum ConnectionStatus { disconnected, connecting, connected }

class WebSocketService {
  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  Timer? _pingTimer;

  final _sensorController =
      StreamController<SensorData>.broadcast();
  final _statusController =
      StreamController<ConnectionStatus>.broadcast();

  Stream<SensorData> get sensorStream => _sensorController.stream;
  Stream<ConnectionStatus> get statusStream => _statusController.stream;

  String _ip   = '192.168.100.97';
  int    _port = 81;

  String get currentIp => _ip;

  // Incarca IP salvat din SharedPreferences
  Future<void> loadSavedIp() async {
    final prefs = await SharedPreferences.getInstance();
    _ip = prefs.getString('esp32_ip') ?? '192.168.100.97';
  }

  // Seteaza IP-ul si salveaza in SharedPreferences
  void configure(String ip, {int port = 81}) async {
    _ip   = ip;
    _port = port;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('esp32_ip', ip);
  }

  // Initiaza conexiunea cu ESP32
  void connect() {
    _statusController.add(ConnectionStatus.connecting);

    try {
      final uri = Uri.parse('ws://$_ip:$_port');
      _channel  = WebSocketChannel.connect(uri);

      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone:  _onDone,
      );

      _statusController.add(ConnectionStatus.connected);
      _startPing();
    } catch (e) {
      _onError(e);
    }
  }

  // Proceseaza mesajele primite de la ESP32
  void _onMessage(dynamic message) {
    try {
      final Map<String, dynamic> json = jsonDecode(message as String);
      final data = SensorData.fromJson(json);
      _sensorController.add(data);
    } catch (e) {
      // Mesaj invalid, ignoram
    }
  }

  void _onError(dynamic error) {
    _statusController.add(ConnectionStatus.disconnected);
    _scheduleReconnect();
  }

  void _onDone() {
    _statusController.add(ConnectionStatus.disconnected);
    _scheduleReconnect();
  }

  // Incearca reconectarea la fiecare 5 secunde
  void _scheduleReconnect() {
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), connect);
  }

  // Trimite ping la ESP32 pentru a mentine conexiunea activa
  void _startPing() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      try {
        _channel?.sink.add('ping');
      } catch (_) {}
    });
  }

  void disconnect() {
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _statusController.add(ConnectionStatus.disconnected);
  }

  void dispose() {
    disconnect();
    _sensorController.close();
    _statusController.close();
  }
}