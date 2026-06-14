import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/models/user_profile.dart';
import '../services/firebase_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final _firebaseService = FirebaseService();

  AuthStatus   _status  = AuthStatus.unknown;
  UserProfile? _profile;
  String?      _errorMessage;

  AuthStatus   get status       => _status;
  UserProfile? get profile      => _profile;
  String?      get errorMessage => _errorMessage;

  bool get isAuthenticated =>
      _status == AuthStatus.authenticated;

  AuthProvider() {
    _firebaseService.authStateChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? user) async {
  if (user == null) {
    _status  = AuthStatus.unauthenticated;
    _profile = null;
    notifyListeners();
  } else {
    _profile = await _firebaseService.getUserProfile(user.uid);
    _status  = AuthStatus.authenticated;
    notifyListeners();
  }
}

  Future<bool> login(String email, String password) async {
    try {
      _errorMessage = null;
      await _firebaseService.signIn(email, password);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required int    age,
    required String fitnessLevel,
  }) async {
    try {
      _errorMessage = null;
      final credential =
          await _firebaseService.register(email, password);

      final profile = UserProfile(
        uid:                  credential.user!.uid,
        name:                 name,
        email:                email,
        age:                  age,
        fitnessLevel:         fitnessLevel,
        healthNotes:          [],
        notificationsEnabled: true,
      );

      await _firebaseService.saveUserProfile(profile);
      _profile = profile;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(UserProfile updated) async {
    await _firebaseService.saveUserProfile(updated);
    _profile = updated;
    notifyListeners();
  }

  Future<void> logout() async {
    await _firebaseService.signOut();
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      await _firebaseService.sendPasswordReset(email);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
      notifyListeners();
      return false;
    }
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}