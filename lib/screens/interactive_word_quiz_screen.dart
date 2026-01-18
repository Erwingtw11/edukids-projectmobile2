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

class InteractiveWordQuizScreen extends StatefulWidget {
  const InteractiveWordQuizScreen({super.key});

  @override
  State<InteractiveWordQuizScreen> createState() => _InteractiveWordQuizScreenState();
}

class _InteractiveWordQuizScreenState extends State<InteractiveWordQuizScreen> {
  final Random _random = Random();
  late FlutterTts _flutterTts;
  
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _showResult = false;
  
  final List<Map<String, dynamic>> _wordBank = [
    {'word': 'ROTI', 'emoji': '🍞', 'masked': [1, 3]},
    {'word': 'BOLA', 'emoji': '⚽', 'masked': [1, 3]},
    {'word': 'BUKU', 'emoji': '📖', 'masked': [1, 3]},
    {'word': 'KEJU', 'emoji': '🧀', 'masked': [1, 3]},
    {'word': 'SAPI', 'emoji': '🐄', 'masked': [1, 3]},
    {'word': 'KAKI', 'emoji': '🦶', 'masked': [1, 3]},
    {'word': 'JAM', 'emoji': '⏰', 'masked': [1]},
    {'word': 'TAS', 'emoji': '🎒', 'masked': [1]},
    {'word': 'IKAN', 'emoji': '🐟', 'masked': [0, 2]},
    {'word': 'TOPI', 'emoji': '🎩', 'masked': [1, 3]},
  ];
  
  List<Map<String, dynamic>> _questions = [];
  List<String?> _userAnswers = [];
  String? _selectedBankLetter;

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
    _questions = List.from(_wordBank)..shuffle();
    _questions = _questions.take(10).toList();
    _loadCurrentQuestion();
  }

  void _loadCurrentQuestion() {
    final currentWord = _questions[_currentQuestionIndex]['word'] as String;
    final maskedIndices = _questions[_currentQuestionIndex]['masked'] as List<int>;
    _userAnswers = List.generate(currentWord.length, (index) => maskedIndices.contains(index) ? null : currentWord[index]);
    _selectedBankLetter = null;
  }

  void _onLetterTap(String letter) {
    setState(() => _selectedBankLetter = letter);
  }

  void _onSlotTap(int index) {
    final isMasked = (_questions[_currentQuestionIndex]['masked'] as List<int>).contains(index);
    if (!isMasked || _userAnswers[index] != null) return;
    if (_selectedBankLetter != null) {
      final correctLetter = _questions[_currentQuestionIndex]['word'][index];
      if (_selectedBankLetter == correctLetter) {
        setState(() { _userAnswers[index] = _selectedBankLetter; _selectedBankLetter = null; });
        _checkWordCompletion();
      } else {
        _showErrorFeedback();
      }
    }
  }

  void _checkWordCompletion() {
    if (!_userAnswers.contains(null)) {
      _score++;
      _speakCurrentWord();
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        if (_currentQuestionIndex < _questions.length - 1) {
          setState(() { _currentQuestionIndex++; _loadCurrentQuestion(); });
        } else {
          setState(() => _showResult = true);
          _playAppreciationSound();
          _saveResults();
        }
      });
    }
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
          type: 'huruf',
          correctAnswers: _score,
          totalQuestions: _questions.length,
        ),
      );
    }
  }

  Future<void> _speakCurrentWord() async {
    final word = _questions[_currentQuestionIndex]['word'].toLowerCase();
    await _flutterTts.speak("Benar! Ini adalah $word");
  }

  void _showErrorFeedback() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('😊 Coba lagi ya 😊', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red,
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 20, left: 50, right: 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Future<void> _playAppreciationSound() async {
    final percentage = (_score / _questions.length * 100).round();
    String message = percentage == 100 ? "Luar biasa! Kamu pintar sekali!" : (percentage >= 60 ? "Hebat! Teruslah berlatih ya!" : "Tetap semangat! Coba lagi ya!");
    await _flutterTts.speak(message);
  }

  @override
  void dispose() { _flutterTts.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_showResult) return _buildResultScreen();

    final question = _questions[_currentQuestionIndex];
    final lettersBank = ['A', 'I', 'U', 'E', 'O', ..._getExtraLetters(question['word'])];
    lettersBank.shuffle();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.green, size: 32), onPressed: () => Navigator.pop(context)),
        title: SizedBox(width: 150, child: ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: (_currentQuestionIndex + 1) / 10, minHeight: 12, backgroundColor: Colors.grey[200], valueColor: const AlwaysStoppedAnimation<Color>(Colors.green)))),
        actions: [Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Text('${_currentQuestionIndex + 1}/10', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18))))],
      ),
      body: Column(
        children: [
          Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
            const SizedBox(height: 20),
            Container(width: 160, height: 160, decoration: BoxDecoration(color: Colors.green.withOpacity(0.05), borderRadius: BorderRadius.circular(40), border: Border.all(color: Colors.green.withOpacity(0.1), width: 4)), child: Center(child: Text(question['emoji'], style: const TextStyle(fontSize: 90)))),
            const SizedBox(height: 60),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_userAnswers.length, (index) => GestureDetector(onTap: () => _onSlotTap(index), child: _buildLetterSlot(_userAnswers[index], (question['masked'] as List<int>).contains(index))))),
          ]))),
          Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.grey[50], borderRadius: const BorderRadius.vertical(top: Radius.circular(40)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))]), child: Column(children: [
            const Text('Pilih huruf yang hilang:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.blueGrey)),
            const SizedBox(height: 20),
            Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: lettersBank.map((l) => GestureDetector(onTap: () => _onLetterTap(l), child: _buildBankLetter(l))).toList()),
            const SizedBox(height: 20),
          ])),
        ],
      ),
    );
  }

  List<String> _getExtraLetters(String word) {
    final extra = <String>[];
    for (int idx in (_questions[_currentQuestionIndex]['masked'] as List<int>)) {
      if (!['A','I','U','E','O'].contains(word[idx])) extra.add(word[idx]);
    }
    return extra;
  }

  Widget _buildLetterSlot(String? l, bool isMasked) {
    return Container(width: 55, height: 65, margin: const EdgeInsets.symmetric(horizontal: 5), decoration: BoxDecoration(color: l != null ? (isMasked ? Colors.green : Colors.blue.withOpacity(0.1)) : Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: l != null ? Colors.transparent : Colors.green.withOpacity(0.3), width: 3)), child: Center(child: Text(l ?? '', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: isMasked ? Colors.white : Colors.blueGrey))));
  }

  Widget _buildBankLetter(String l) {
    final isSelected = _selectedBankLetter == l;
    return Container(width: 50, height: 60, decoration: BoxDecoration(color: isSelected ? Colors.green : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.withOpacity(isSelected ? 1.0 : 0.3), width: 2.5)), child: Center(child: Text(l, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.green))));
  }

  Widget _buildResultScreen() {
    return Scaffold(backgroundColor: Colors.white, body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(_score >= 80 ? '⭐' : '🎈', style: const TextStyle(fontSize: 100)),
      const SizedBox(height: 20),
      Text(_score >= 80 ? 'Pintar Membaca' : 'Anak Hebat!', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
      Text('Skor Kamu: $_score / 10', style: const TextStyle(fontSize: 24, color: Colors.blueGrey)),
      const SizedBox(height: 40),
      ActionButton(
        label: 'Main Lagi', 
        onPressed: () { setState(() { _score = 0; _currentQuestionIndex = 0; _showResult = false; _generateQuestions(); }); }, 
        backgroundColor: Colors.green,
        width: 220,
      ),
      const SizedBox(height: 16),
      ActionButton(
        label: 'Kembali', 
        onPressed: () => Navigator.pop(context), 
        backgroundColor: Colors.grey,
        width: 220,
      ),
    ])));
  }
}
