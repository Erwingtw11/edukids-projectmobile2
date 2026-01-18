import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../constants/app_constants.dart';
import '../widgets/action_button.dart';
import '../widgets/loading_widget.dart';
import 'dengar_huruf_screen.dart';
import 'tulis_huruf_screen.dart';
import 'quiz_huruf_screen.dart';
import 'latihan_huruf_screen.dart';

class BelajarHurufScreen extends StatefulWidget {
  const BelajarHurufScreen({super.key});

  @override
  State<BelajarHurufScreen> createState() => _BelajarHurufScreenState();
}

class _BelajarHurufScreenState extends State<BelajarHurufScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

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

    // Mark current letter as completed when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markAsCompleted();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _nextLetter() {
    if (_currentIndex < hurufList.length - 1) {
      _currentIndex++;
      _animationController.reset();
      _animationController.forward();
      setState(() {});
      _markAsCompleted();
    }
  }

  void _previousLetter() {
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
        !progressProvider.isHurufCompleted(hurufList[_currentIndex])) {
      progressProvider.updateHurufProgress(
        userId: userId,
        huruf: hurufList[_currentIndex],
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

    final currentHuruf = hurufList[_currentIndex];
    final example = hurufExamples[currentHuruf] ?? '';
    final isCompleted = progressProvider.isHurufCompleted(currentHuruf);
    final gradient = AppColors.getLetterGradient(_currentIndex);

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
          'Belajar Huruf',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '${_currentIndex + 1}/26',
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
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              // Progress bar
              LinearProgressIndicator(
                value: (_currentIndex + 1) / hurufList.length,
                minHeight: 6,
                backgroundColor: Colors.grey.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primary,
                ),
              ),

              const SizedBox(height: 32),

              // Letter display
              Center(
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      gradient: gradient,
                      shape: BoxShape.circle,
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
                        // Letter
                        Text(
                          currentHuruf,
                          style: AppTextStyles.letterDisplayStyle,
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
                        '🎯 $currentHuruf untuk $example',
                        style: AppTextStyles.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DengarHurufScreen(huruf: currentHuruf),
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
                        onPressed: _currentIndex > 0 ? _previousLetter : () {},
                        backgroundColor: _currentIndex > 0
                            ? AppColors.primary
                            : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ActionButton(
                        label: 'Selanjutnya →',
                        onPressed: _currentIndex < hurufList.length - 1
                            ? _nextLetter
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
          onTap: () => _navigateToFeature(label),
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

  void _navigateToFeature(String label) {
    final currentHuruf = hurufList[_currentIndex];

    if (label.contains('Dengar')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DengarHurufScreen(huruf: currentHuruf),
        ),
      );
    } else if (label.contains('Tulis')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TulisHurufScreen(huruf: currentHuruf),
        ),
      );
    } else if (label.contains('Quiz')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const QuizHurufScreen()),
      );
    } else if (label.contains('Latihan')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LatihanHurufScreen()),
      );
    }
  }
}
