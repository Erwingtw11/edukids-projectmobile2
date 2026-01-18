import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final int age;
  final String avatar;
  final DateTime createdAt;
  final bool musicEnabled;
  final bool soundEffectsEnabled;

  UserModel({
    required this.id,
    required this.name,
    required this.age,
    required this.avatar,
    required this.createdAt,
    this.musicEnabled = true,
    this.soundEffectsEnabled = true,
  });

  /// Convert UserModel to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'avatar': avatar,
      'createdAt': Timestamp.fromDate(createdAt),
      'musicEnabled': musicEnabled,
      'soundEffectsEnabled': soundEffectsEnabled,
    };
  }

  /// Create UserModel from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Try new format first (fields at root level)
    if (data.containsKey('name') && data.containsKey('age')) {
      return UserModel(
        id: doc.id,
        name: data['name'] ?? '',
        age: data['age'] ?? 3,
        avatar: data['avatar'] ?? 'default',
        createdAt: data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
        musicEnabled: data['musicEnabled'] ?? true,
        soundEffectsEnabled: data['soundEffectsEnabled'] ?? true,
      );
    }

    // Fallback to old format (nested under 'profile')
    if (data.containsKey('profile')) {
      final profile = data['profile'] as Map<String, dynamic>;
      return UserModel(
        id: doc.id,
        name: profile['name'] ?? '',
        age: profile['age'] ?? 3,
        avatar: profile['avatar'] ?? 'default',
        createdAt: profile['createdAt'] != null
            ? (profile['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
        musicEnabled: data['musicEnabled'] ?? true,
        soundEffectsEnabled: data['soundEffectsEnabled'] ?? true,
      );
    }

    // Fallback to defaults
    return UserModel(
      id: doc.id,
      name: 'User',
      age: 3,
      avatar: 'default',
      createdAt: DateTime.now(),
      musicEnabled: true,
      soundEffectsEnabled: true,
    );
  }

  /// Copy with method for immutability
  UserModel copyWith({
    String? id,
    String? name,
    int? age,
    String? avatar,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
