import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';
import '../models/quiz_model.dart';
import '../widgets/action_button.dart';

class QuizScreen extends StatefulWidget {
  final String quizType; // 'huruf' or 'angka'

  const QuizScreen({super.key, required this.quizType});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;
  int _selectedAnswer = -1;
  bool _answered = false;
  bool _isShowingFeedback = false;
  late List<QuizQuestion> _questions;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
  }

  void _generateQuestions() {
    // Generate 10 pertanyaan berdasarkan tipe quiz
    _questions = QuizQuestion.generateQuestions(
      type: widget.quizType,
      numberOfQuestions: 10,
    );
  }

  void _selectAnswer(int index) {
    if (!_answered) {
      setState(() {
        _selectedAnswer = index;
        _answered = true;
        _isShowingFeedback = true;

        // Check if answer is correct
        if (_questions[_currentQuestionIndex].correctAnswerIndex == index) {
          _correctAnswers++;
        }
      });

      // Show feedback for 2 seconds then move to next question
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _nextQuestion();
        }
      });
    }
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = -1;
        _answered = false;
        _isShowingFeedback = false;
      });
    } else {
      _showQuizResult();
    }
  }

  void _showQuizResult() {
    final score = ((_correctAnswers / _questions.length) * 100).toInt();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          '🎉 Quiz Selesai!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Score circle
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    score >= 80 ? Colors.green : Colors.orange,
                    score >= 80 ? Colors.lightGreen : Colors.amber,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (score >= 80 ? Colors.green : Colors.orange)
                        .withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$score%',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Stats
            Text(
              'Jawaban Benar: $_correctAnswers/${_questions.length}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            // Feedback message
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: score >= 80
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                score >= 80
                    ? '✨ Sangat Bagus! Terus belajar ya!'
                    : '💪 Bagus! Coba lagi untuk hasil yang lebih baik!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: score >= 80 ? Colors.green : Colors.orange,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveQuizResult(score);
              Navigator.pop(context);
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  void _saveQuizResult(int score) {
    final authProvider = context.read<AuthProvider>();
    final quizProvider = context.read<QuizProvider>();
    final userId = authProvider.user?.uid;

    if (userId != null) {
      quizProvider.saveQuizResult(
        userId: userId,
        result: QuizResultModel(
          date: DateTime.now(),
          score: score,
          type: widget.quizType,
          correctAnswers: _correctAnswers,
          totalQuestions: _questions.length,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final question = _questions[_currentQuestionIndex];
    final progress = ((_currentQuestionIndex + 1) / _questions.length) * 100;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Quiz ${widget.quizType == 'huruf' ? 'Huruf' : 'Angka'}',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '${_currentQuestionIndex + 1}/${_questions.length}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress / 100,
                  minHeight: 8,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Question card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.blue, Colors.purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      question.question,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      question.displayImage,
                      style: const TextStyle(fontSize: 60),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Answer options
              ...List.generate(
                question.options.length,
                (index) => _buildAnswerOption(
                  index: index,
                  option: question.options[index],
                  isCorrect: index == question.correctAnswerIndex,
                  isSelected: _selectedAnswer == index,
                  isAnswered: _answered,
                  isFeedback: _isShowingFeedback,
                ),
              ),
              const SizedBox(height: 20),

              // Skip/Next button
              if (_answered && !_isShowingFeedback)
                ActionButton(
                  label: _currentQuestionIndex == _questions.length - 1
                      ? 'Lihat Hasil'
                      : 'Soal Berikutnya',
                  onPressed: _nextQuestion,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerOption({
    required int index,
    required String option,
    required bool isCorrect,
    required bool isSelected,
    required bool isAnswered,
    required bool isFeedback,
  }) {
    Color backgroundColor = Colors.white;
    Color borderColor = Colors.grey.withOpacity(0.3);
    Color textColor = Colors.black87;

    if (isAnswered) {
      if (isSelected && isCorrect) {
        // Jawaban benar yang dipilih
        backgroundColor = Colors.green.withOpacity(0.1);
        borderColor = Colors.green;
        textColor = Colors.green;
      } else if (isSelected && !isCorrect) {
        // Jawaban salah yang dipilih
        backgroundColor = Colors.red.withOpacity(0.1);
        borderColor = Colors.red;
        textColor = Colors.red;
      } else if (!isSelected && isCorrect) {
        // Jawaban benar yang tidak dipilih (ditunjukkan sebagai referensi)
        backgroundColor = Colors.green.withOpacity(0.05);
        borderColor = Colors.green;
        textColor = Colors.green;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: isAnswered ? null : () => _selectAnswer(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Option letter (A, B, C, D)
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isAnswered
                      ? textColor.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    String.fromCharCode(65 + index), // A, B, C, D
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Option text
              Expanded(
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),

              // Feedback icon
              if (isAnswered && isSelected)
                Text(
                  isCorrect ? '✓' : '✗',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isCorrect ? Colors.green : Colors.red,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuizQuestion {
  final String question;
  final String displayImage;
  final List<String> options;
  final int correctAnswerIndex;

  QuizQuestion({
    required this.question,
    required this.displayImage,
    required this.options,
    required this.correctAnswerIndex,
  });

  /// Generate random quiz questions
  static List<QuizQuestion> generateQuestions({
    required String type,
    required int numberOfQuestions,
  }) {
    List<QuizQuestion> questions = [];

    if (type == 'huruf') {
      questions = _generateHurufQuestions(numberOfQuestions);
    } else if (type == 'angka') {
      questions = _generateAngkaQuestions(numberOfQuestions);
    }

    return questions;
  }

  static List<QuizQuestion> _generateHurufQuestions(int count) {
    const hurufList = [
      'A',
      'B',
      'C',
      'D',
      'E',
      'F',
      'G',
      'H',
      'I',
      'J',
      'K',
      'L',
      'M',
      'N',
      'O',
      'P',
      'Q',
      'R',
      'S',
      'T',
      'U',
      'V',
      'W',
      'X',
      'Y',
      'Z',
    ];
    const hurufNames = [
      'A',
      'B',
      'C',
      'D',
      'E',
      'F',
      'G',
      'H',
      'I',
      'J',
      'K',
      'L',
      'M',
      'N',
      'O',
      'P',
      'Q',
      'R',
      'S',
      'T',
      'U',
      'V',
      'W',
      'X',
      'Y',
      'Z',
    ];

    List<QuizQuestion> questions = [];
    final random = DateTime.now().millisecondsSinceEpoch;

    for (int i = 0; i < count; i++) {
      final idx = (random + i) % hurufList.length;
      final correctHuruf = hurufList[idx];
      final correctIndex = i % 4;

      final options = <String>[];
      for (int j = 0; j < 4; j++) {
        if (j == correctIndex) {
          options.add(correctHuruf);
        } else {
          final randomIdx = (random + i + j + 1) % hurufList.length;
          options.add(hurufList[randomIdx]);
        }
      }

      questions.add(
        QuizQuestion(
          question: 'Huruf mana yang benar?',
          displayImage: correctHuruf,
          options: options,
          correctAnswerIndex: correctIndex,
        ),
      );
    }

    return questions;
  }

  static List<QuizQuestion> _generateAngkaQuestions(int count) {
    const angkaList = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    const angkaNames = [
      'Nol',
      'Satu',
      'Dua',
      'Tiga',
      'Empat',
      'Lima',
      'Enam',
      'Tujuh',
      'Delapan',
      'Sembilan',
      'Sepuluh',
    ];

    List<QuizQuestion> questions = [];
    final random = DateTime.now().millisecondsSinceEpoch;

    for (int i = 0; i < count; i++) {
      final idx = (random + i) % angkaList.length;
      final correctNumber = angkaList[idx];
      final correctNumberName = angkaNames[idx];
      final correctIndex = i % 4;

      final options = <String>[];
      for (int j = 0; j < 4; j++) {
        if (j == correctIndex) {
          options.add(correctNumberName);
        } else {
          final randomIdx = (random + i + j + 1) % angkaList.length;
          options.add(angkaNames[randomIdx]);
        }
      }

      questions.add(
        QuizQuestion(
          question: 'Angka berapa?',
          displayImage: _getAngkaEmojis(correctNumber),
          options: options,
          correctAnswerIndex: correctIndex,
        ),
      );
    }

    return questions;
  }

  static String _getAngkaEmojis(int number) {
    return '😊 ' * number + (number == 0 ? '(Nol)' : '');
  }
}
