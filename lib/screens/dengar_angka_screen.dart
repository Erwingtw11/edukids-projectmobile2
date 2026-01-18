 import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../constants/app_constants.dart';
import '../widgets/action_button.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';

class DengarAngkaScreen extends StatefulWidget {
  final int angka;

  const DengarAngkaScreen({super.key, required this.angka});

  @override
  State<DengarAngkaScreen> createState() => _DengarAngkaScreenState();
}

class _DengarAngkaScreenState extends State<DengarAngkaScreen>
    with SingleTickerProviderStateMixin {
  late FlutterTts _flutterTts;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isSpeaking = false;

  // Use global constants


  @override
  void initState() {
    super.initState();
    _flutterTts = FlutterTts();
    _initializeTts();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(() {
      setState(() => _isSpeaking = true);
      _animationController.repeat(reverse: true);
    });

    _flutterTts.setCompletionHandler(() async {
      setState(() => _isSpeaking = false);
      _animationController.stop();
      _animationController.reset();

      // Mark 'dengar' subtask as completed
      final authProvider = context.read<AuthProvider>();
      final progressProvider = context.read<ProgressProvider>();
      final userId = authProvider.user?.uid;

      if (userId != null) {
        await progressProvider.updateAngkaSubtask(
          userId: userId,
          angka: widget.angka,
          subtask: 'dengar',
        );
      }
    });

    _flutterTts.setErrorHandler((msg) {
      setState(() => _isSpeaking = false);
      _animationController.stop();
      _animationController.reset();
    });
  }

  Future<void> _speakNumber() async {
    final angkaName = angkaNames[widget.angka] ?? '${widget.angka}';
    final text = '$angkaName';

    await _flutterTts.speak(text);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final angkaName = angkaNames[widget.angka] ?? '${widget.angka}';

    final gradient = AppColors.getNumberGradient(widget.angka % 11);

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
          'Dengar Angka',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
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
                          '${widget.angka}',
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
                              widget.angka,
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

              const SizedBox(height: 60),

              // Info text
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '🎯 Angka ${widget.angka} adalah $angkaName',
                      style: AppTextStyles.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tekan tombol speaker untuk mendengarkan!',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 60),

              // Speaker button
              GestureDetector(
                onTap: _speakNumber,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _isSpeaking
                        ? AppColors.getNumberGradient(widget.angka % 11)
                        : const LinearGradient(
                            colors: [Colors.orange, Colors.deepOrange],
                          ),
                    boxShadow: _isSpeaking
                        ? [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 3,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                  ),
                  child: Icon(
                    _isSpeaking ? Icons.volume_up : Icons.volume_down,
                    color: Colors.white,
                    size: 35,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                _isSpeaking
                    ? 'Sedang berbicara...'
                    : 'Tekan untuk mendengarkan',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: _isSpeaking ? Colors.orange : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 60),

              // Back button
              ActionButton(
                label: 'Kembali',
                onPressed: () => Navigator.pop(context),
                backgroundColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
