import 'package:cloud_firestore/cloud_firestore.dart';

class BadgeModel {
  final String id;
  final String name;
  final String description;
  final String icon;
  final DateTime unlockedAt;
  final String type; // 'huruf', 'angka', 'quiz', 'streak'

  BadgeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.unlockedAt,
    required this.type,
  });

  /// Convert to JSON untuk Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'unlockedAt': Timestamp.fromDate(unlockedAt),
      'type': type,
    };
  }

  /// Create from JSON
  factory BadgeModel.fromJson(Map<String, dynamic> json) {
    return BadgeModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '🏆',
      unlockedAt: (json['unlockedAt'] as Timestamp).toDate(),
      type: json['type'] ?? 'quiz',
    );
  }
}

class BadgeConfig {
  static final Map<String, BadgeModel> predefinedBadges = {
    'huruf_master': BadgeModel(
      id: 'huruf_master',
      name: 'Huruf Master',
      description: 'Selesaikan semua 26 huruf',
      icon: '🔤',
      unlockedAt: DateTime.now(),
      type: 'huruf',
    ),
    'angka_master': BadgeModel(
      id: 'angka_master',
      name: 'Angka Master',
      description: 'Selesaikan semua 10 angka',
      icon: '🔢',
      unlockedAt: DateTime.now(),
      type: 'angka',
    ),
    'quiz_pro': BadgeModel(
      id: 'quiz_pro',
      name: 'Quiz Pro',
      description: 'Jawab 100 soal quiz',
      icon: '⭐',
      unlockedAt: DateTime.now(),
      type: 'quiz',
    ),
    'accuracy_expert': BadgeModel(
      id: 'accuracy_expert',
      name: 'Accuracy Expert',
      description: 'Dapatkan akurasi 90% dalam quiz',
      icon: '🎯',
      unlockedAt: DateTime.now(),
      type: 'quiz',
    ),
    'streak_7': BadgeModel(
      id: 'streak_7',
      name: 'Week Warrior',
      description: 'Belajar selama 7 hari berturut-turut',
      icon: '🔥',
      unlockedAt: DateTime.now(),
      type: 'streak',
    ),
  };
}
