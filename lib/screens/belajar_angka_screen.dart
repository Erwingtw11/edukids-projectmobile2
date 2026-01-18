import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../constants/app_constants.dart';
import '../widgets/action_button.dart';
import '../widgets/loading_widget.dart';
import 'dengar_angka_screen.dart';
import 'tulis_angka_screen.dart';
import 'quiz_angka_screen.dart';
import 'latihan_angka_screen.dart';

class BelajarAngkaScreen extends StatefulWidget {
  const BelajarAngkaScreen({super.key});

  @override
  State<BelajarAngkaScreen> createState() => _BelajarAngkaScreenState();
}

class _BelajarAngkaScreenState extends State<BelajarAngkaScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  // Animation controller


  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();

    // Mark current number as completed when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markAsCompleted();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _nextAngka() {
    if (_currentIndex < angkaList.length - 1) {
      _currentIndex++;
      _animationController.reset();
      _animationController.forward();
      setState(() {});
      _markAsCompleted();
    }
  }

  void _previousAngka() {
    if (_currentIndex > 0) {
      _currentIndex--;
      _animationController.reset();
      _animationController.forward();
      setState(() {});
    }
  }

  void _markAsCompleted() {
    final authProvider = context.read<AuthProvider>();
    final progressProvider = context.read<ProgressProvider>();
    final userId = authProvider.user?.uid;

    if (userId != null &&
        !progressProvider.isAngkaCompleted(angkaList[_currentIndex])) {
      progressProvider.updateAngkaProgress(
        userId: userId,
        angka: angkaList[_currentIndex],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final progressProvider = context.watch<ProgressProvider>();
    final userId = authProvider.user?.uid;

    if (userId == null) {
      return const Scaffold(body: LoadingWidget());
    }

    final currentAngka = angkaList[_currentIndex];
    final example = angkaNames[currentAngka] ?? '';
    final isCompleted = progressProvider.isAngkaCompleted(currentAngka);
    final gradient = AppColors.getNumberGradient(_currentIndex);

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
          'Belajar Angka',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '${_currentIndex + 1}/10',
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
        child: Column(
          children: [
            // Progress bar
            LinearProgressIndicator(
              value: (_currentIndex + 1) / angkaList.length,
              minHeight: 6,
              backgroundColor: Colors.grey.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),

            const SizedBox(height: 32),

            // Number display dengan visual counting
            Center(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 200,
                  height: 220,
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
                      // Number besar di atas
                      Positioned(
                        top: 20,
                        child: Text(
                          '$currentAngka',
                          style: AppTextStyles.letterDisplayStyle,
                        ),
                      ),
                      // Visual counting dengan emojis
                      Positioned(
                        bottom: 30,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: List.generate(
                            currentAngka,
                            (index) => ScaleTransition(
                              scale: Tween<double>(begin: 0, end: 1).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Interval(
                                    index * 0.05,
                                    (index * 0.05) + 0.3,
                                    curve: Curves.elasticOut,
                                  ),
                                ),
                              ),
                              child: const Text(
                                '😊',
                                style: TextStyle(fontSize: 20),
                              ),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '🎯 $currentAngka adalah $example',
                      style: AppTextStyles.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DengarAngkaScreen(angka: currentAngka),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🔊', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 12),
                            Text(
                              'Dengarkan',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildActionButton('🔊\nDengar', Colors.orange),
                  _buildActionButton('✍️\nTulis', Colors.blue),
                  _buildActionButton('🎮\nQuiz', Colors.purple),
                  _buildActionButton('📝\nLatihan', Colors.green),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: '← Sebelumnya',
                      onPressed: _currentIndex > 0 ? _previousAngka : () {},
                      backgroundColor: _currentIndex > 0
                          ? AppColors.primary
                          : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ActionButton(
                      label: 'Selanjutnya →',
                      onPressed: _currentIndex < angkaList.length - 1
                          ? _nextAngka
                          : () {
                              Navigator.pop(context);
                            },
                      backgroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigate to appropriate screen based on label
            if (label.contains('Dengar')) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      DengarAngkaScreen(angka: angkaList[_currentIndex]),
                ),
              );
            } else if (label.contains('Tulis')) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TulisAngkaScreen(angka: angkaList[_currentIndex]),
                ),
              );
            } else if (label.contains('Quiz')) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QuizAngkaScreen(),
                ),
              );
            } else if (label.contains('Latihan')) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LatihanAngkaScreen(),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
