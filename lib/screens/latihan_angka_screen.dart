import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../constants/app_constants.dart';
import '../widgets/action_button.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';

class LatihanAngkaScreen extends StatefulWidget {
  const LatihanAngkaScreen({super.key});

  @override
  State<LatihanAngkaScreen> createState() => _LatihanAngkaScreenState();
}

class _LatihanAngkaScreenState extends State<LatihanAngkaScreen>
    with SingleTickerProviderStateMixin {
  List<int> _practiceNumbers = [];
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  // Use constants for data


  @override
  void initState() {
    super.initState();
    _generatePracticeNumbers();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  void _generatePracticeNumbers() {
    // Generate 10 random numbers for practice
    final random = Random();
    _practiceNumbers = [];
    final availableNumbers = List<int>.from(angkaList);

    for (int i = 0; i < 10 && availableNumbers.isNotEmpty; i++) {
      final randomIndex = random.nextInt(availableNumbers.length);
      _practiceNumbers.add(availableNumbers[randomIndex]);
      availableNumbers.removeAt(randomIndex);
    }

    if (_practiceNumbers.length < 10) {
      // Fill remaining with duplicates if needed
      while (_practiceNumbers.length < 10) {
        _practiceNumbers.add(angkaList[random.nextInt(angkaList.length)]);
      }
    }
  }

  void _nextNumber() {
    if (_currentIndex < _practiceNumbers.length - 1) {
      _currentIndex++;
      _animationController.reset();
      _animationController.forward();
      setState(() {});
    } else {
      _showCompletionDialog();
    }
  }

  void _previousNumber() {
    if (_currentIndex > 0) {
      _currentIndex--;
      _animationController.reset();
      _animationController.forward();
      setState(() {});
    }
  }

  void _showCompletionDialog() async {
    // Mark 'latihan' subtask as completed for all numbers since it's a general practice
    final authProvider = context.read<AuthProvider>();
    final progressProvider = context.read<ProgressProvider>();
    final userId = authProvider.user?.uid;

    if (userId != null) {
      // Mark latihan subtask for ALL numbers in one go
      await progressProvider.updateMultipleAngkaSubtasks(
        userId: userId,
        numbers: angkaList,
        subtask: 'latihan',
      );
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🎉 Selamat!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        content: const Text(
          'Kamu telah menyelesaikan latihan angka! Bagus sekali! 🌟',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Kembali ke Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_practiceNumbers.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentAngka = _practiceNumbers[_currentIndex];
    final angkaName = angkaNames[currentAngka] ?? '${currentAngka}';

    final gradient = AppColors.getNumberGradient(currentAngka % 11);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Latihan Angka',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '${_currentIndex + 1}/${_practiceNumbers.length}',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Progress bar
              LinearProgressIndicator(
                value: (_currentIndex + 1) / _practiceNumbers.length,
                minHeight: 8,
                backgroundColor: Colors.grey.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primary,
                ),
              ),

              const SizedBox(height: 40),

              // Number display
              Center(
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Number
                        Text(
                          '$currentAngka',
                          style: AppTextStyles.letterDisplayStyle,
                        ),
                        // Visual counting with emojis
                        Positioned(
                          bottom: 20,
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            alignment: WrapAlignment.center,
                            children: List.generate(
                              currentAngka,
                              (index) => const Text(
                                '😊',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Info section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '🎯 $currentAngka adalah $angkaName',
                      style: AppTextStyles.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🧠', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 12),
                          Text(
                            'Pelajari angka ini!',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Tips section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tip: Hitung emoji di bawah angka untuk membantu memahami nilai angka!',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.blue[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 60),

              // Navigation buttons
              Row(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: '← Sebelumnya',
                      onPressed: _currentIndex > 0 ? _previousNumber : () {},
                      backgroundColor: _currentIndex > 0
                          ? AppColors.primary
                          : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ActionButton(
                      label: _currentIndex < _practiceNumbers.length - 1
                          ? 'Selanjutnya →'
                          : 'Selesai 🎉',
                      onPressed: _nextNumber,
                      backgroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Back button
              ActionButton(
                label: 'Kembali ke Menu',
                onPressed: () => Navigator.pop(context),
                backgroundColor: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
