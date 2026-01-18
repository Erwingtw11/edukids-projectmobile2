import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';

class DengarHurufScreen extends StatefulWidget {
  final String huruf;

  const DengarHurufScreen({super.key, required this.huruf});

  @override
  State<DengarHurufScreen> createState() => _DengarHurufScreenState();
}

class _DengarHurufScreenState extends State<DengarHurufScreen>
    with SingleTickerProviderStateMixin {
  late FlutterTts _flutterTts;
  bool _isPlaying = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _flutterTts = FlutterTts();
    _initTts();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("id-ID"); // Indonesian language
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> _speakLetter() async {
    if (_isPlaying) return;

    setState(() {
      _isPlaying = true;
    });

    _animationController.repeat(reverse: true);

    final example = hurufExamples[widget.huruf] ?? '';
    final textToSpeak = "Huruf ${widget.huruf}, untuk ${example}";

    await _flutterTts.speak(textToSpeak);

    _flutterTts.setCompletionHandler(() async {
      setState(() {
        _isPlaying = false;
      });
      _animationController.stop();
      _animationController.reset();

      // Mark 'dengar' subtask as completed
      final authProvider = context.read<AuthProvider>();
      final progressProvider = context.read<ProgressProvider>();
      final userId = authProvider.user?.uid;

      if (userId != null) {
        await progressProvider.updateHurufSubtask(
          userId: userId,
          huruf: widget.huruf,
          subtask: 'dengar',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final example = hurufExamples[widget.huruf] ?? '';
    final gradient = AppColors.getLetterGradient(
      hurufList.indexOf(widget.huruf),
    );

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
          'Dengar Huruf ${widget.huruf}',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFF8F9FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Letter display with animation
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          widget.huruf,
                          style: const TextStyle(
                            fontSize: 100,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Letter information
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          '🎯 Huruf ${widget.huruf}',
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'untuk $example',
                          style: AppTextStyles.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Tekan tombol speaker untuk mendengarkan',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Play button
                        GestureDetector(
                          onTap: _speakLetter,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: _isPlaying
                                  ? const LinearGradient(
                                      colors: [Colors.green, Colors.lightGreen],
                                    )
                                  : AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              boxShadow: _isPlaying
                                  ? [
                                      BoxShadow(
                                        color: Colors.green.withOpacity(0.4),
                                        blurRadius: 20,
                                        spreadRadius: 5,
                                      ),
                                    ]
                                  : [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(
                                          0.3,
                                        ),
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                            ),
                            child: Center(
                              child: Icon(
                                _isPlaying
                                    ? Icons.volume_up
                                    : Icons.volume_up_outlined,
                                color: Colors.white,
                                size: 35,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Button text
                        Text(
                          _isPlaying ? 'Sedang memutar...' : 'Putar Suara',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Additional info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info, color: Colors.amber),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Dengarkan pengucapan huruf dan contoh penggunaannya untuk memahami dengan baik.',
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
