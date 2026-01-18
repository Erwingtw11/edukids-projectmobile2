import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/quiz_model.dart';

class QuizProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  QuizStatsModel? _stats;
  bool _isLoading = false;
  String? _error;

  // Quiz state
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  List<int> _answeredQuestions = [];

  // Getters
  QuizStatsModel? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get correctAnswers => _correctAnswers;
  int get wrongAnswers => _wrongAnswers;
  List<int> get answeredQuestions => _answeredQuestions;

  /// Load quiz stats
  Future<void> loadQuizStats(String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _stats = await _firebaseService.getQuizStats(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Stream quiz stats for real-time updates
  Stream<QuizStatsModel> streamQuizStats(String userId) {
    return _firebaseService.streamQuizStats(userId).map((stats) {
      _stats = stats;
      notifyListeners();
      return stats;
    });
  }

  /// Save quiz result
  Future<bool> saveQuizResult({
    required String userId,
    required QuizResultModel result,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.saveQuizResult(
        userId: userId, 
        result: result
      );

      // Reload stats
      await loadQuizStats(userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Initialize quiz session
  void initializeQuiz() {
    _currentQuestionIndex = 0;
    _correctAnswers = 0;
    _wrongAnswers = 0;
    _answeredQuestions = [];
    notifyListeners();
  }

  /// Record correct answer
  void recordCorrectAnswer(int questionIndex) {
    if (!_answeredQuestions.contains(questionIndex)) {
      _correctAnswers++;
      _answeredQuestions.add(questionIndex);
      notifyListeners();
    }
  }

  /// Record wrong answer
  void recordWrongAnswer(int questionIndex) {
    if (!_answeredQuestions.contains(questionIndex)) {
      _wrongAnswers++;
      _answeredQuestions.add(questionIndex);
      notifyListeners();
    }
  }

  /// Move to next question
  void nextQuestion() {
    _currentQuestionIndex++;
    notifyListeners();
  }

  /// Get overall score percentage
  int getScorePercentage() {
    int total = _correctAnswers + _wrongAnswers;
    if (total == 0) return 0;
    return ((_correctAnswers / total) * 100).toInt();
  }

  /// Get overall accuracy
  double getAccuracy() {
    int total = _correctAnswers + _wrongAnswers;
    if (total == 0) return 0;
    return (_correctAnswers / total) * 100;
  }

  /// Check if answer is correct (used in quiz logic)
  bool isAnswerCorrect(dynamic correctAnswer, dynamic selectedAnswer) {
    return correctAnswer.toString().toLowerCase() ==
        selectedAnswer.toString().toLowerCase();
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
