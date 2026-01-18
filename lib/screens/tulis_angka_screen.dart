import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../constants/app_constants.dart';
import '../widgets/action_button.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';

class TulisAngkaScreen extends StatefulWidget {
  final int angka;

  const TulisAngkaScreen({super.key, required this.angka});

  @override
  State<TulisAngkaScreen> createState() => _TulisAngkaScreenState();
}

class _TulisAngkaScreenState extends State<TulisAngkaScreen> {
  List<Offset?> _points = [];
  bool _showGuide = true;
  final GlobalKey _canvasKey = GlobalKey();

  // Indonesian names for fallback if needed, but should use constants


  void _clearCanvas() {
    setState(() {
      _points.clear();
      _showGuide = true;
    });
  }

  void _finishDrawing() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bagus! Kamu sudah menulis angka ${widget.angka} 🎉'),
        duration: const Duration(seconds: 2),
      ),
    );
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
          'Tulis Angka',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Number display
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      '${widget.angka}',
                      style: AppTextStyles.letterDisplayStyle.copyWith(
                        fontSize: 60,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      angkaName,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Instructions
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
                        'Cobalah menulis angka ${widget.angka} di area bawah ini dengan jari atau stylus kamu!',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.blue[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Drawing canvas
              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      // Drawing area
                      GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            RenderBox renderBox =
                                _canvasKey.currentContext!.findRenderObject()
                                    as RenderBox;
                            Offset localPosition = renderBox.globalToLocal(
                              details.globalPosition,
                            );
                            _points.add(localPosition);
                            _showGuide = false;
                          });
                        },
                        onPanEnd: (details) {
                          _points.add(null);
                        },
                        child: CustomPaint(
                          key: _canvasKey,
                          painter: DrawingPainter(_points),
                          size: Size.infinite,
                        ),
                      ),

                      // Guide text
                      if (_showGuide)
                        Center(
                          child: Text(
                            'Mulai menulis di sini...',
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: Colors.grey.withOpacity(0.5),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: 'Hapus',
                      onPressed: _clearCanvas,
                      backgroundColor: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ActionButton(
                      label: 'Selesai',
                      onPressed: _finishDrawing,
                      backgroundColor: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Back button
              ActionButton(
                label: 'Kembali',
                onPressed: () async {
                  // Mark 'tulis' subtask as completed
                  final authProvider = context.read<AuthProvider>();
                  final progressProvider = context.read<ProgressProvider>();
                  final userId = authProvider.user?.uid;

                  if (userId != null) {
                    await progressProvider.updateAngkaSubtask(
                      userId: userId,
                      angka: widget.angka,
                      subtask: 'tulis',
                    );
                  }

                  Navigator.pop(context);
                },
                backgroundColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<Offset?> points;

  DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.black
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
}
