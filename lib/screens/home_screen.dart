import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../widgets/menu_card.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  StreamSubscription? _progressSubscription;

  @override
  void initState() {
    super.initState();
    // Start listening to progress updates as soon as the screen is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.user?.uid;
      if (userId != null) {
        _progressSubscription = context
            .read<ProgressProvider>()
            .streamProgress(userId)
            .listen((_) {});
      }
    });
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userId = authProvider.user?.uid;

    if (userId == null) {
      return const Scaffold(body: LoadingWidget());
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _buildAppBar(authProvider),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _buildHomeTab(userId),
            _buildProfileTab(userId),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(AuthProvider authProvider) {
    return AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      ),
      elevation: 0,
      title: Text(
        'EduKids',
        style: AppTextStyles.headlineLarge.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Center(
              child: Text(
                authProvider.userModel?.avatar ?? '👶', 
                style: const TextStyle(fontSize: 20)
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHomeTab(String userId) {
    final authProvider = context.watch<AuthProvider>();
    final progressProvider = context.watch<ProgressProvider>();

    // Check if all letters are fully completed (all subtasks done)
    final isHurufCompleted =
        progressProvider.progress?.getFullyCompletedHurufCount() == 26;

    // Check if all numbers are fully completed (all subtasks done)
    final isAngkaCompleted =
        progressProvider.progress?.getFullyCompletedAngkaCount() == 10;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Welcome section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${authProvider.userModel?.name ?? 'Teman'}! 👋',
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ayo belajar hal-hal menarik hari ini!',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),

          // Mascot section
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                Text('🎓', style: TextStyle(fontSize: 80)),
                const SizedBox(height: 16),
                Text(
                  'Ayo Belajar!',
                  style: AppTextStyles.displaySmall.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),

          // Menu cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // Huruf card
                MenuCard(
                  title: 'Belajar Huruf\nA-Z',
                  icon: '🔤',
                  gradient: AppColors.orangeGradient,
                  isCompleted: isHurufCompleted,
                  onTap: () {
                    Navigator.of(context).pushNamed('/belajar-huruf');
                  },
                ),
                const SizedBox(height: 24),
                // Angka card
                MenuCard(
                  title: 'Belajar Angka\n0-9',
                  icon: '🔢',
                  gradient: AppColors.greenGradient,
                  isCompleted: isAngkaCompleted,
                  onTap: () {
                    Navigator.of(context).pushNamed('/belajar-angka');
                  },
                ),
                const SizedBox(height: 24),
                // Quiz card - Huruf
                MenuCard(
                  title: 'Quiz\nHuruf',
                  icon: '🎯',
                  gradient: AppColors.purpleGradient,
                  badge: '10 Soal',
                  onTap: () {
                    Navigator.of(context).pushNamed('/quiz-huruf');
                  },
                ),
                const SizedBox(height: 24),
                // Quiz card - Angka
                MenuCard(
                  title: 'Quiz\nAngka',
                  icon: '⭐',
                  gradient: AppColors.pinkGradient,
                  badge: '10 Soal',
                  onTap: () {
                    Navigator.of(context).pushNamed('/quiz-angka');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }



  Widget _buildProfileTab(String userId) {
    final authProvider = context.watch<AuthProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: Center(
              child: Text(
                authProvider.userModel?.avatar ?? '👶', 
                style: const TextStyle(fontSize: 60)
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Name
          Text(
            authProvider.userModel?.name ?? 'Pengguna',
            style: AppTextStyles.headlineMedium,
          ),
          // Age
          Text(
            'Umur: ${authProvider.userModel?.age ?? '-'} tahun',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 32),

          // Edit & Settings button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pushNamed('/profile');
              },
              child: const Text(
                '⚙️ Pengaturan Lengkap',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Logout button
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Keluar?'),
                      content: const Text(
                        'Apakah kamu yakin ingin keluar dari akun?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<AuthProvider>().logout().then((_) {
                              Navigator.of(
                                context,
                              ).pushReplacementNamed('/login');
                            });
                          },
                          child: const Text('Keluar'),
                        ),
                      ],
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Center(
                  child: Text(
                    'Keluar',
                    style: AppTextStyles.buttonLarge.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.bodyMedium),
          Icon(icon, color: AppColors.primary),
        ],
      ),
    );
  }
}
