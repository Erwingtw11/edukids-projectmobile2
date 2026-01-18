import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityModel {
  final String id;
  final DateTime date;
  final String type; // 'belajar_huruf', 'belajar_angka', 'quiz'
  final int durationMinutes;
  final String
  details; // Contoh: 'Belajar huruf A-F' atau 'Quiz Angka - Score 85'

  ActivityModel({
    required this.id,
    required this.date,
    required this.type,
    required this.durationMinutes,
    required this.details,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': Timestamp.fromDate(date),
      'type': type,
      'durationMinutes': durationMinutes,
      'details': details,
    };
  }

  /// Create from JSON
  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] ?? '',
      date: (json['date'] as Timestamp).toDate(),
      type: json['type'] ?? 'quiz',
      durationMinutes: json['durationMinutes'] ?? 0,
      details: json['details'] ?? '',
    );
  }

  /// Get emoji berdasarkan tipe activity
  String getTypeEmoji() {
    switch (type) {
      case 'belajar_huruf':
        return '🔤';
      case 'belajar_angka':
        return '🔢';
      case 'quiz':
        return '🎯';
      default:
        return '📚';
    }
  }

  /// Get label tipe activity
  String getTypeLabel() {
    switch (type) {
      case 'belajar_huruf':
        return 'Belajar Huruf';
      case 'belajar_angka':
        return 'Belajar Angka';
      case 'quiz':
        return 'Quiz';
      default:
        return 'Aktivitas';
    }
  }
}
