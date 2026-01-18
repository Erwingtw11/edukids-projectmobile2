import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';

class ProgressModel {
  final List<String> completedHuruf;
  final String lastLearnedHuruf;
  final int totalTimeHuruf;
  final Map<String, Map<String, bool>> hurufSubtasksCompleted;

  final List<int> completedAngka;
  final int lastLearnedAngka;
  final int totalTimeAngka;
  final Map<int, Map<String, bool>> angkaSubtasksCompleted;

  ProgressModel({
    required this.completedHuruf,
    required this.lastLearnedHuruf,
    required this.totalTimeHuruf,
    required this.hurufSubtasksCompleted,
    required this.completedAngka,
    required this.lastLearnedAngka,
    required this.totalTimeAngka,
    required this.angkaSubtasksCompleted,
  });

  /// Create ProgressModel from Firestore documents
  factory ProgressModel.fromFirestore({
    required DocumentSnapshot hurufDoc,
    required DocumentSnapshot angkaDoc,
  }) {
    final hurufData = hurufDoc.data() as Map<String, dynamic>?;
    final angkaData = angkaDoc.data() as Map<String, dynamic>?;

    // Parse huruf subtasks
    final hurufSubtasksRaw =
        hurufData?['subtasksCompleted'] as Map<String, dynamic>? ?? {};
    final hurufSubtasksCompleted = <String, Map<String, bool>>{};
    hurufSubtasksRaw.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        hurufSubtasksCompleted[key] = Map<String, bool>.from(value);
      }
    });

    // Parse angka subtasks
    final angkaSubtasksRaw =
        angkaData?['subtasksCompleted'] as Map<String, dynamic>? ?? {};
    final angkaSubtasksCompleted = <int, Map<String, bool>>{};
    angkaSubtasksRaw.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        angkaSubtasksCompleted[int.parse(key)] = Map<String, bool>.from(value);
      }
    });

    return ProgressModel(
      completedHuruf: List<String>.from(hurufData?['completed'] ?? []),
      lastLearnedHuruf: hurufData?['lastLearned'] ?? '',
      totalTimeHuruf: hurufData?['totalTime'] ?? 0,
      hurufSubtasksCompleted: hurufSubtasksCompleted,
      completedAngka: List<int>.from(angkaData?['completed'] ?? []),
      lastLearnedAngka: angkaData?['lastLearned'] ?? 0,
      totalTimeAngka: angkaData?['totalTime'] ?? 0,
      angkaSubtasksCompleted: angkaSubtasksCompleted,
    );
  }

  /// Get progress percentage for huruf (0-100)
  int getHurufProgress() {
    return ((getFullyCompletedHurufCount() / 26) * 100).toInt();
  }

  /// Get progress percentage for angka (0-100)
  int getAngkaProgress() {
    return ((getFullyCompletedAngkaCount() / 10) * 100).toInt();
  }

  /// Check if huruf subtask is completed
  bool isHurufSubtaskCompleted(String huruf, String subtask) {
    return hurufSubtasksCompleted[huruf]?[subtask] ?? false;
  }

  /// Check if angka subtask is completed
  bool isAngkaSubtaskCompleted(int angka, String subtask) {
    return angkaSubtasksCompleted[angka]?[subtask] ?? false;
  }

  /// Check if huruf is fully completed (all subtasks done)
  bool isHurufFullyCompleted(String huruf) {
    final subtasks = hurufSubtasksCompleted[huruf];
    if (subtasks == null) return false;
    return subtasks['dengar'] == true &&
        subtasks['tulis'] == true &&
        subtasks['quiz'] == true &&
        subtasks['latihan'] == true;
  }

  /// Check if angka is fully completed (all subtasks done)
  bool isAngkaFullyCompleted(int angka) {
    final subtasks = angkaSubtasksCompleted[angka];
    if (subtasks == null) return false;
    return subtasks['dengar'] == true &&
        subtasks['tulis'] == true &&
        subtasks['quiz'] == true &&
        subtasks['latihan'] == true;
  }

  /// Get count of fully completed huruf
  int getFullyCompletedHurufCount() {
    return hurufList.where((huruf) => isHurufFullyCompleted(huruf)).length;
  }

  /// Get count of fully completed angka
  int getFullyCompletedAngkaCount() {
    return angkaList.where((angka) => isAngkaFullyCompleted(angka)).length;
  }

  /// Copy with method
  ProgressModel copyWith({
    List<String>? completedHuruf,
    String? lastLearnedHuruf,
    int? totalTimeHuruf,
    Map<String, Map<String, bool>>? hurufSubtasksCompleted,
    List<int>? completedAngka,
    int? lastLearnedAngka,
    int? totalTimeAngka,
    Map<int, Map<String, bool>>? angkaSubtasksCompleted,
  }) {
    return ProgressModel(
      completedHuruf: completedHuruf ?? this.completedHuruf,
      lastLearnedHuruf: lastLearnedHuruf ?? this.lastLearnedHuruf,
      totalTimeHuruf: totalTimeHuruf ?? this.totalTimeHuruf,
      hurufSubtasksCompleted:
          hurufSubtasksCompleted ?? this.hurufSubtasksCompleted,
      completedAngka: completedAngka ?? this.completedAngka,
      lastLearnedAngka: lastLearnedAngka ?? this.lastLearnedAngka,
      totalTimeAngka: totalTimeAngka ?? this.totalTimeAngka,
      angkaSubtasksCompleted:
          angkaSubtasksCompleted ?? this.angkaSubtasksCompleted,
    );
  }
}
