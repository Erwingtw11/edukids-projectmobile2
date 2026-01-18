import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../constants/app_constants.dart';
import '../widgets/action_button.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';

class QuizAngkaScreen extends StatefulWidget {
  const QuizAngkaScreen({super.key});

  @override
  State<QuizAngkaScreen> createState() => _QuizAngkaScreenState();
}

class _QuizAngkaScreenState extends State<QuizAngkaScreen> {
  int _currentQuestion = 0;
  int _score = 0;
  List<Map<String, dynamic>> _questions = [];
  bool _showResult = false;
  int _selectedAnswer = -1;
  bool _quizCompleted = false;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
  }

  void _generateQuestions() {
    _questions = [];
    final random = Random();
    final usedNumbers = <int>{};

    for (int i = 0; i < 10; i++) {
      int correctNumber;
      do {
        correctNumber = angkaList[random.nextInt(angkaList.length)];
      } while (usedNumbers.contains(correctNumber));

      usedNumbers.add(correctNumber);

      final wrongAnswers = <int>[];
      while (wrongAnswers.length < 3) {
        final wrongNumber = angkaList[random.nextInt(angkaList.length)];
        if (wrongNumber != correctNumber && !wrongAnswers.contains(wrongNumber)) {
          wrongAnswers.add(wrongNumber);
        }
      }

      final allAnswers = [correctNumber, ...wrongAnswers];
      allAnswers.shuffle();

      _questions.add({
        'question': 'Angka berapa ini?',
        'number': correctNumber,
        'answers': allAnswers,
        'correct': correctNumber,
      });
    }
  }

  void _checkAnswer(int answer) {
    setState(() {
      _selectedAnswer = answer;
      if (answer == _questions[_currentQuestion]['correct']) {
        _score++;
      }
      _showResult = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentQuestion < _questions.length - 1) {
        setState(() {
          _currentQuestion++;
          _showResult = false;
          _selectedAnswer = -1;
        });
      } else {
        _showFinalResult();
      }
    });
  }

  void _showFinalResult() async {
    if (_score >= 7) {
      final authProvider = context.read<AuthProvider>();
      final progressProvider = context.read<ProgressProvider>();
      final userId = authProvider.user?.uid;
      if (userId != null) {
        await progressProvider.updateMultipleAngkaSubtasks(
          userId: userId,
          numbers: angkaList,
          subtask: 'quiz',
        );
      }
    }
    setState(() => _quizCompleted = true);
  }

  void _restartQuiz() {
    setState(() {
      _currentQuestion = 0;
      _score = 0;
      _selectedAnswer = -1;
      _showResult = false;
      _quizCompleted = false;
    });
    _generateQuestions();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_quizCompleted) return _buildResultView();

    final question = _questions[_currentQuestion];
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
        title: const Text('Quiz Angka', style: TextStyle(color: Colors.white)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            LinearProgressIndicator(value: (_currentQuestion + 1) / 10, color: AppColors.primary),
            const SizedBox(height: 40),
            Text(question['question'], style: AppTextStyles.headlineMedium),
            const SizedBox(height: 40),
            Container(
              width: 120, height: 120,
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
              child: Center(child: Text('${question['number']}', style: const TextStyle(fontSize: 60, color: Colors.white, fontWeight: FontWeight.bold))),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16,
                children: (question['answers'] as List<int>).map((ans) {
                  Color bg = Colors.white;
                  if (_showResult) {
                    if (ans == question['correct']) bg = Colors.green;
                    else if (ans == _selectedAnswer) bg = Colors.red;
                  }
                  return ElevatedButton(
                    onPressed: _showResult ? null : () => _checkAnswer(ans),
                    style: ElevatedButton.styleFrom(backgroundColor: bg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: Text('$ans', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView() {
    final perc = (_score / 10 * 100).round();
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(perc >= 60 ? '🎉' : '💪', style: const TextStyle(fontSize: 80)),
            Text('Skor: $_score / 10', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 40),
            ActionButton(label: 'Ulangi', onPressed: _restartQuiz, backgroundColor: AppColors.primary),
            const SizedBox(height: 16),
            ActionButton(label: 'Kembali', onPressed: () => Navigator.pop(context), backgroundColor: Colors.grey),
          ],
        ),
      ),
    );
  }
}
