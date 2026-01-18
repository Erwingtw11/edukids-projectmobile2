import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../widgets/action_button.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';
import '../models/quiz_model.dart';

class InteractiveMathQuizScreen extends StatefulWidget {
  const InteractiveMathQuizScreen({super.key});

  @override
  State<InteractiveMathQuizScreen> createState() => _InteractiveMathQuizScreenState();
}

class _InteractiveMathQuizScreenState extends State<InteractiveMathQuizScreen> {
  final Random _random = Random();
  late FlutterTts _flutterTts;
  
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _showResult = false;
  bool _isAnswered = false;

  final List<String> _icons = [
    '🧪', '🔬', '🥼', '🌡️', '🩺', '🚑', '🩹', '💊',
    '🧸', '🎨', '🚀', '🎈', '🍎', '🍌', '🍓', '🍇',
    '🐶', '🐱', '🐰', '🦁',
  ];

  final Map<String, String> _iconNames = {
    '🧪': 'Tabung', '🔬': 'Mikroskop', '🥼': 'Baju Lab', '🌡️': 'Termometer',
    '🩺': 'Stetoskop', '🚑': 'Ambulans', '🩹': 'Plester', '💊': 'Obat',
    '🧸': 'Boneka', '🎨': 'Palet Lukis', '🚀': 'Roket', '🎈': 'Balon',
    '🍎': 'Apel', '🍌': 'Pisang', '🍓': 'Stroberi', '🍇': 'Anggur',
    '🐶': 'Anjing', '🐱': 'Kucing', '🐰': 'Kelinci', '🦁': 'Singa',
  };

  @override
  void initState() {
    super.initState();
    _initializeTts();
    _generateQuestions();
  }

  Future<void> _initializeTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
  }

  void _generateQuestions() {
    _questions = [];
    for (int i = 0; i < 10; i++) {
      int result = _random.nextInt(9) + 2; 
      int num1 = _random.nextInt(result - 1) + 1; 
      int num2 = result - num1;
      String icon = _icons[_random.nextInt(_icons.length)];

      List<int> options = [result];
      while (options.length < 3) {
        int wrong = _random.nextInt(10) + 1;
        if (!options.contains(wrong)) options.add(wrong);
      }
      options.shuffle();

      _questions.add({
        'num1': num1,
        'num2': num2,
        'result': result,
        'icon': icon,
        'options': options,
      });
    }
  }

  void _answerQuestion(int selected) {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswer = selected;
      _isAnswered = true;
      if (selected == _questions[_currentQuestionIndex]['result']) {
        _score++;
        _showFeedback(true);
      } else {
        _showFeedback(false);
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedAnswer = null;
          _isAnswered = false;
        });
      } else {
        _finishQuiz();
      }
    });
  }

  void _finishQuiz() {
    setState(() => _showResult = true);
    _playAppreciationSound();
    _saveResults();
  }

  void _saveResults() {
    final authProvider = context.read<AuthProvider>();
    final quizProvider = context.read<QuizProvider>();
    final userId = authProvider.user?.uid;

    if (userId != null) {
      quizProvider.saveQuizResult(
        userId: userId,
        result: QuizResultModel(
          date: DateTime.now(),
          score: (_score / _questions.length * 100).toInt(),
          type: 'angka',
          correctAnswers: _score,
          totalQuestions: _questions.length,
        ),
      );
    }
  }

  Future<void> _playAppreciationSound() async {
    final percentage = (_score / _questions.length * 100).round();
    String message = '';
    if (percentage == 100) message = "Luar biasa! Kamu jenius, semua jawaban benar!";
    else if (percentage >= 80) message = "Hebat sekali! Kamu sangat pintar berhitung!";
    else if (percentage >= 60) message = "Bagus! Kamu sudah cukup pintar, teruslah berlatih!";
    else message = "Jangan menyerah! Ayo coba lagi, kamu pasti bisa!";
    await _flutterTts.speak(message);
  }

  void _showFeedback(bool isCorrect) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isCorrect ? '🌟 Hebat! 🌟' : '😊 Coba lagi ya 😊', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: isCorrect ? Colors.green : Colors.red,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.4, left: 50, right: 50),
      ),
    );
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_showResult) return _buildResultScreen();

    final question = _questions[_currentQuestionIndex];
    final String objectName = _iconNames[question['icon']] ?? 'Benda';
    
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.blueAccent, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: SizedBox(
          width: 150,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _questions.length,
              minHeight: 8,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.orangeAccent),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('${_currentQuestionIndex + 1}/10', style: const TextStyle(color: Colors.blueAccent, fontSize: 16, fontWeight: FontWeight.bold))),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.05), blurRadius: 15, spreadRadius: 2)],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(child: _buildObjectGroup(question['num1'], question['icon'])),
                          Container(width: 3, height: 80, color: Colors.blue.withOpacity(0.1)),
                          Expanded(child: _buildObjectGroup(question['num2'], question['icon'])),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Berapa jumlah $objectName\ndi atas?', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent, height: 1.2)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: (question['options'] as List<int>).map((opt) {
                  bool isCorrect = opt == question['result'];
                  bool isSelected = _selectedAnswer == opt;
                  Color btnColor = isSelected ? (isCorrect ? Colors.green : Colors.red) : Colors.white;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: ActionButton(
                        label: '$opt',
                        onPressed: () => _answerQuestion(opt),
                        backgroundColor: btnColor,
                        textColor: isSelected ? Colors.white : Colors.blueAccent,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildObjectGroup(int count, String icon) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: List.generate(count, (index) => Text(icon, style: const TextStyle(fontSize: 32))),
    );
  }

  Widget _buildResultScreen() {
    final percentage = (_score / _questions.length * 100).round();
    String badge = percentage >= 80 ? '⭐' : (percentage >= 60 ? '🎈' : '💪');
    String title = percentage >= 80 ? 'Pintar Berhitung' : (percentage >= 60 ? 'Anak Hebat' : 'Semangat!');

    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              Text(badge, style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 20),
              Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
              Text('Skor Kamu: $_score / 10', style: const TextStyle(fontSize: 20, color: Colors.blueGrey)),
              const SizedBox(height: 40),
              ActionButton(
                label: 'Main Lagi', 
                onPressed: () { setState(() { _score = 0; _currentQuestionIndex = 0; _showResult = false; _generateQuestions(); }); }, 
                backgroundColor: Colors.blueAccent,
                width: 220,
              ),
              const SizedBox(height: 16),
              ActionButton(
                label: 'Kembali', 
                onPressed: () => Navigator.pop(context), 
                backgroundColor: Colors.grey,
                width: 220,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
