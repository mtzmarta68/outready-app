import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/models/sensor_data.dart';
import '../core/models/user_profile.dart';

class FirebaseService {
  final _auth      = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // --- Auth ---

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email:    email,
      password: password,
    );
  }

  Future<UserCredential> register(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email:    email,
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  // --- User Profile ---

  Future<void> saveUserProfile(UserProfile profile) {
    return _firestore
        .collection('users')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromMap(doc.data()!);
  }

  // --- Sensor History ---

  // Salveaza o inregistrare de senzor in Firestore
  Future<void> saveSensorReading(SensorData data) {
    final uid = currentUser?.uid;
    if (uid == null) return Future.value();

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('sensor_history')
        .add(data.toMap());
  }

  // Aduce ultimele N inregistrari ale utilizatorului
  Future<List<SensorData>> getSensorHistory({int limit = 50}) async {
    final uid = currentUser?.uid;
    if (uid == null) return [];

    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('sensor_history')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return SensorData(
        temperature: (data['temperature'] as num).toDouble(),
        humidity:    (data['humidity']    as num).toDouble(),
        pressure:    (data['pressure']    as num).toDouble(),
        lightLux:    (data['light_lux']   as num).toDouble(),
        pm25:        (data['pm25']        as num).toDouble(),
        timestamp:   DateTime.parse(data['timestamp'] as String),
      );
    }).toList();
  }

  // Aduce istoricul din ultimele N zile — filtrat in Dart, fara index compus
  Future<List<SensorData>> getSensorHistoryByDays(int days) async {
    final uid = currentUser?.uid;
    if (uid == null) return [];

    final from = DateTime.now().subtract(Duration(days: days));

    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('sensor_history')
        .orderBy('timestamp', descending: true)
        .limit(500)
        .get();

    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          return SensorData(
            temperature: (data['temperature'] as num).toDouble(),
            humidity:    (data['humidity']    as num).toDouble(),
            pressure:    (data['pressure']    as num).toDouble(),
            lightLux:    (data['light_lux']   as num).toDouble(),
            pm25:        (data['pm25']        as num).toDouble(),
            timestamp:   DateTime.parse(data['timestamp'] as String),
          );
        })
        .where((d) => d.timestamp.isAfter(from))  // filtram in Dart
        .toList();
  }
}