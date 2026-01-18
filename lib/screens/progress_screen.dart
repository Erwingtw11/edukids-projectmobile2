import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../models/progress_model.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userId = authProvider.user?.uid;
    return Scaffold(
      backgroundColor: Colors.white,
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
          'Progres Belajar',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: userId == null 
        ? const Center(child: CircularProgressIndicator())
        : Consumer<ProgressProvider>(
            builder: (context, progressProvider, _) {
              return StreamBuilder<ProgressModel>(
                stream: progressProvider.streamProgress(userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData) {
                return const Center(child: Text('Belum ada data progres'));
              }

              final progress = snapshot.data!;

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header summary
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.blue, Colors.purple],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.2),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '📚 Ringkasan Pembelajaran',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildSummaryItem(
                                  label: 'Total Jam',
                                  value:
                                      '${((progress.totalTimeHuruf + progress.totalTimeAngka) ~/ 60)}h',
                                  emoji: '⏱️',
                                ),
                                _buildSummaryItem(
                                  label: 'Huruf Dikuasai',
                                  value:
                                      '${progress.getFullyCompletedHurufCount()}/26',
                                  emoji: '🔤',
                                ),
                                _buildSummaryItem(
                                  label: 'Angka Dikuasai',
                                  value:
                                      '${progress.getFullyCompletedAngkaCount()}/10',
                                  emoji: '🔢',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Huruf Progress Card
                      _buildProgressCard(
                        title: '🔤 Pembelajaran Huruf',
                        progress: progress.getHurufProgress(),
                        completedCount: progress.getFullyCompletedHurufCount(),
                        totalCount: 26,
                        color: Colors.blue,
                        lastItem: progress.lastLearnedHuruf.isNotEmpty
                            ? 'Terakhir: ${progress.lastLearnedHuruf}'
                            : 'Belum dimulai',
                      ),
                      const SizedBox(height: 16),

                      // Angka Progress Card
                      _buildProgressCard(
                        title: '🔢 Pembelajaran Angka',
                        progress: progress.getAngkaProgress(),
                        completedCount: progress.getFullyCompletedAngkaCount(),
                        totalCount: 10,
                        color: Colors.green,
                        lastItem: progress.lastLearnedAngka > 0
                            ? 'Terakhir: ${progress.lastLearnedAngka}'
                            : 'Belum dimulai',
                      ),
                      const SizedBox(height: 24),

                      // Weekly Activity
                      const Text(
                        '📅 Aktivitas Minggu Ini',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildWeeklyCalendar(),
                      const SizedBox(height: 24),

                      // Badges
                      const Text(
                        '🏆 Badges & Pencapaian',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildBadgesGrid(progress),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required String value,
    required String emoji,
  }) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8)),
        ),
      ],
    );
  }

  Widget _buildProgressCard({
    required String title,
    required int progress,
    required int completedCount,
    required int totalCount,
    required Color color,
    required String lastItem,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),

          // Progress bar dengan animasi
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress / 100,
              minHeight: 12,
              backgroundColor: Colors.grey.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),

          // Progress text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedCount/$totalCount Dikuasai',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Text(
                '$progress%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Last learned
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              lastItem,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyCalendar() {
    final days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final today = DateTime.now();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (index) {
        final date = today.subtract(Duration(days: 6 - index));
        final isToday = date.day == today.day && date.month == today.month;
        final hasActivity =
            index % 3 == 0; // Mock data: aktivitas setiap 3 hari

        return Column(
          children: [
            Text(
              days[index],
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasActivity
                    ? Colors.green.withOpacity(0.8)
                    : Colors.grey.withOpacity(0.2),
                border: isToday
                    ? Border.all(color: AppColors.primary, width: 2)
                    : null,
              ),
              child: Center(
                child: Text(
                  hasActivity ? '✓' : '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildBadgesGrid(ProgressModel progress) {
    final badges = [
      {
        'name': 'Huruf Master',
        'icon': '🔤',
        'unlocked': progress.getHurufProgress() == 100,
      },
      {
        'name': 'Angka Master',
        'icon': '🔢',
        'unlocked': progress.getAngkaProgress() == 100,
      },
      {
        'name': 'Quiz Pro',
        'icon': '⭐',
        'unlocked':
            progress.getHurufProgress() == 100 &&
            progress.getAngkaProgress() == 100,
      },
      {
        'name': 'Week Warrior',
        'icon': '🔥',
        'unlocked': (progress.totalTimeHuruf + progress.totalTimeAngka) > 10,
      },
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: badges.map((badge) {
        final unlocked = badge['unlocked'] as bool;
        return Container(
          decoration: BoxDecoration(
            color: unlocked
                ? Colors.amber.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: unlocked ? Colors.amber : Colors.grey,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                (badge['icon'] as String),
                style: TextStyle(
                  fontSize: 32,
                  color: Colors.black.withOpacity(unlocked ? 1 : 0.4),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  (badge['name'] as String),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: unlocked ? Colors.black87 : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
