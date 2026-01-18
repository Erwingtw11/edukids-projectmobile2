import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResultModel {
  final DateTime date;
  final int score;
  final String type; // 'huruf' or 'angka'
  final int correctAnswers;
  final int totalQuestions;

  QuizResultModel({
    required this.date,
    required this.score,
    required this.type,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  /// Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'date': Timestamp.fromDate(date),
      'score': score,
      'type': type,
      'correctAnswers': correctAnswers,
      'totalQuestions': totalQuestions,
    };
  }

  /// Create from JSON
  factory QuizResultModel.fromJson(Map<String, dynamic> json) {
    return QuizResultModel(
      date: (json['date'] as Timestamp).toDate(),
      score: json['score'] ?? 0,
      type: json['type'] ?? 'huruf',
      correctAnswers: json['correctAnswers'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 10,
    );
  }

  /// Get accuracy percentage
  double getAccuracy() {
    return (correctAnswers / totalQuestions) * 100;
  }
}

class QuizStatsModel {
  final int totalQuizzes;
  final int correctAnswers;
  final int wrongAnswers;
  final int highScore;
  final List<QuizResultModel> quizHistory;

  QuizStatsModel({
    required this.totalQuizzes,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.highScore,
    required this.quizHistory,
  });

  /// Get overall accuracy
  double getOverallAccuracy() {
    if (totalQuizzes == 0) return 0;
    return (correctAnswers / (correctAnswers + wrongAnswers)) * 100;
  }

  /// Create from Firestore document
  factory QuizStatsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    List<QuizResultModel> history = [];
    if (data?['quizHistory'] != null) {
      for (var item in data!['quizHistory']) {
        history.add(QuizResultModel.fromJson(item));
      }
    }

    return QuizStatsModel(
      totalQuizzes: data?['totalQuizzes'] ?? 0,
      correctAnswers: data?['correctAnswers'] ?? 0,
      wrongAnswers: data?['wrongAnswers'] ?? 0,
      highScore: data?['highScore'] ?? 0,
      quizHistory: history,
    );
  }

  /// Copy with method
  QuizStatsModel copyWith({
    int? totalQuizzes,
    int? correctAnswers,
    int? wrongAnswers,
    int? highScore,
    List<QuizResultModel>? quizHistory,
  }) {
    return QuizStatsModel(
      totalQuizzes: totalQuizzes ?? this.totalQuizzes,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      highScore: highScore ?? this.highScore,
      quizHistory: quizHistory ?? this.quizHistory,
    );
  }
}
