import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants/colors.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/quiz_provider.dart';
import '../models/progress_model.dart';
import '../models/quiz_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'pdf_preview_screen.dart';

class LaporanOrangTuaScreen extends StatefulWidget {
  const LaporanOrangTuaScreen({super.key});

  @override
  State<LaporanOrangTuaScreen> createState() => _LaporanOrangTuaScreenState();
}

class _LaporanOrangTuaScreenState extends State<LaporanOrangTuaScreen> {
  bool _isExporting = false;

  Future<void> _exportReport() async {
    final authProvider = context.read<AuthProvider>();
    final progressProvider = context.read<ProgressProvider>();
    final quizProvider = context.read<QuizProvider>();
    
    final userModel = authProvider.userModel;
    final progress = progressProvider.progress;
    final quizStats = quizProvider.stats;

    if (userModel == null || progress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data belum lengkap untuk diunduh')),
      );
      return;
    }

    setState(() => _isExporting = true);

    try {
      final pdf = pw.Document();

      // Load fonts (using standard fonts for simplicity, or google fonts if needed)
      // For Indonesia/English text, standard font is usually fine.
      
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Laporan Pembelajaran EduKids',
                        style: pw.TextStyle(
                            fontSize: 24, fontWeight: pw.FontWeight.bold)),
                    pw.Text(
                        DateFormat('dd MMMM yyyy', 'id_ID')
                            .format(DateTime.now()),
                        style: const pw.TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Profil Anak',
                        style: pw.TextStyle(
                            fontSize: 18, fontWeight: pw.FontWeight.bold)),
                    pw.Divider(),
                    pw.Row(children: [
                      pw.Text('Nama: ',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(userModel.name),
                    ]),
                    pw.SizedBox(height: 5),
                    pw.Row(children: [
                      pw.Text('Usia: ',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text('${userModel.age} Tahun'),
                    ]),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Ringkasan Progress',
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                context: context,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                data: <List<String>>[
                  <String>['Kategori', 'Detail'],
                  <String>[
                    'Huruf Dikuasai',
                    '${progress.completedHuruf.length}/26 (${progress.completedHuruf.join(', ')})'
                  ],
                  <String>[
                    'Angka Dikuasai',
                    '${progress.completedAngka.length}/10 (${progress.completedAngka.join(', ')})'
                  ],
                  <String>[
                    'Total Waktu Belajar',
                    _formatDuration(progress.totalTimeHuruf + progress.totalTimeAngka)
                  ],
                  <String>[
                    'Total Kuis',
                    '${quizStats?.totalQuizzes ?? 0} Kali'
                  ],
                  <String>[
                    'Nilai Kuis Tertinggi',
                    '${quizStats?.highScore ?? 0}'
                  ],
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text('Saran:',
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Bullet(
                  text: 'Ajak anak belajar secara rutin 15-20 menit sehari.'),
              pw.Bullet(
                  text: 'Berikan pujian setiap kali anak menyelesaikan tantangan.'),
            ];
          },
        ),
      );

      final pdfData = await pdf.save();

      if (!mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PdfPreviewScreen(
            pdfData: pdfData,
            fileName: 'Laporan_EduKids_${userModel.name}.pdf',
          ),
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Laporan siap dicetak/disimpan'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat laporan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final progressProvider = context.watch<ProgressProvider>();
    final quizProvider = context.watch<QuizProvider>();
    final userId = authProvider.user?.uid; // Parent ID
    final userModel = authProvider.userModel; // Active Profile Model

    if (userId == null || userModel == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Laporan Orang Tua',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: ElevatedButton.icon(
                icon: _isExporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.download),
                label: const Text('Unduh'),
                onPressed: _isExporting ? null : _exportReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  disabledBackgroundColor: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<ProgressModel>(
        stream: progressProvider.streamProgress(userId),
        builder: (context, snapshot) {
          // Allow showing partial data if we have it, even if connection is waiting
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final progress = snapshot.data ?? ProgressModel(
            completedHuruf: [],
            lastLearnedHuruf: '',
            totalTimeHuruf: 0,
            hurufSubtasksCompleted: {},
            completedAngka: [],
            lastLearnedAngka: 0,
            totalTimeAngka: 0,
            angkaSubtasksCompleted: {},
          );

          // Load quiz stats if not loaded
           if (quizProvider.stats == null && !quizProvider.isLoading) {
              // Delay to avoid build phase errors
              WidgetsBinding.instance.addPostFrameCallback((_) {
                quizProvider.loadQuizStats(userId);
              });
           }

          final quizStats = quizProvider.stats;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header dengan nama anak
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.indigo, Colors.purple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.indigo.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Laporan Pembelajaran',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.orange, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${quizStats?.totalQuizzes ?? 0} Kuis Selesai',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          userModel.name,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Usia: ${userModel.age} tahun',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary cards
                  const Text(
                    '📈 Ringkasan Pembelajaran',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Total time spent
                  _buildSummaryCard(
                    title: 'Total Waktu Belajar',
                    value: _formatDuration(
                      progress.totalTimeHuruf + progress.totalTimeAngka,
                    ),
                    subtitle: 'Sejak pendaftaran',
                    emoji: '⏱️',
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),

                  // Quiz Stats Card
                  _buildSummaryCard(
                    title: 'Performa Kuis',
                    value: '${quizStats?.highScore ?? 0}%',
                    subtitle: 'Skor Tertinggi',
                    emoji: '🏆',
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),

                  // Mastered letters
                  _buildSummaryCard(
                    title: 'Huruf yang Dikuasai',
                    value: '${progress.completedHuruf.length}/26',
                    subtitle: progress.completedHuruf.isNotEmpty
                        ? 'Terakhir: ${progress.lastLearnedHuruf}'
                        : 'Belum ada yang dikuasai',
                    emoji: '🔤',
                    color: Colors.purple,
                  ),
                  const SizedBox(height: 12),

                  // Mastered numbers
                  _buildSummaryCard(
                    title: 'Angka yang Dikuasai',
                    value: '${progress.completedAngka.length}/10',
                    subtitle: progress.completedAngka.isNotEmpty
                        ? 'Terakhir: ${progress.lastLearnedAngka}'
                        : 'Belum ada yang dikuasai',
                    emoji: '🔢',
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 24),

                  // Completed items section
                  if (progress.completedHuruf.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '✓ Huruf yang Sudah Dikuasai',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.purple.withOpacity(0.3),
                            ),
                          ),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: progress.completedHuruf.map((huruf) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.purple,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  huruf,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),

                  if (progress.completedAngka.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '✓ Angka yang Sudah Dikuasai',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.3),
                            ),
                          ),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: progress.completedAngka.map((angka) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$angka',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),

                  // Recommendations
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '💡 Saran untuk Orang Tua',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildTip(
                          '🎯',
                          'Tingkatkan Konsistensi',
                          'Coba ajak anak belajar setiap hari untuk hasil maksimal',
                        ),
                        const SizedBox(height: 12),
                        _buildTip(
                          '⏰',
                          'Waktu Belajar Optimal',
                          'Disarankan 15-20 menit per hari untuk anak usia 3-5 tahun',
                        ),
                        const SizedBox(height: 12),
                        _buildTip(
                          '🎉',
                          'Berikan Pujian',
                          'Apresiasi setiap pencapaian anak untuk meningkatkan motivasi',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Generated date
                  Center(
                    child: Text(
                      'Laporan dibuat: ${DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now())}',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String subtitle,
    required String emoji,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(String emoji, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;

    if (hours > 0) {
      return '$hours jam ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return '< 1m';
    }
  }
}
