class UserProfile {
  final String uid;
  final String name;
  final String email;
  final int age;
  final String fitnessLevel;      // beginner / intermediate / advanced
  final List<String> healthNotes; // ex: asthma, allergies, heart condition
  final bool notificationsEnabled;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.age,
    required this.fitnessLevel,
    required this.healthNotes,
    required this.notificationsEnabled,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid:                  map['uid'] ?? '',
      name:                 map['name'] ?? '',
      email:                map['email'] ?? '',
      age:                  map['age'] ?? 0,
      fitnessLevel:         map['fitness_level'] ?? 'beginner',
      healthNotes:          List<String>.from(map['health_notes'] ?? []),
      notificationsEnabled: map['notifications_enabled'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid':                    uid,
      'name':                   name,
      'email':                  email,
      'age':                    age,
      'fitness_level':          fitnessLevel,
      'health_notes':           healthNotes,
      'notifications_enabled':  notificationsEnabled,
    };
  }

  // Construieste contextul pentru AI pe baza profilului
  String get aiContext {
    final notes = healthNotes.isEmpty
        ? 'No known health conditions.'
        : 'Health notes: ${healthNotes.join(', ')}.';

    return '''
User profile:
- Name: $name
- Age: $age
- Fitness level: $fitnessLevel
- $notes
''';
  }
}