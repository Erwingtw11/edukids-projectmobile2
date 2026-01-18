import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'constants/colors.dart';
import 'constants/text_styles.dart';
import 'providers/auth_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/settings_provider.dart';
import 'models/progress_model.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/belajar_huruf_screen.dart';
import 'screens/belajar_angka_screen.dart';
import 'screens/interactive_word_quiz_screen.dart';
import 'screens/interactive_math_quiz_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/laporan_orang_tua_screen.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase initialization error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        title: 'EduKids',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ),
          textTheme: TextTheme(
            displayLarge: AppTextStyles.displayLarge,
            displayMedium: AppTextStyles.displayMedium,
            displaySmall: AppTextStyles.displaySmall,
            headlineLarge: AppTextStyles.headlineLarge,
            headlineMedium: AppTextStyles.headlineMedium,
            headlineSmall: AppTextStyles.headlineSmall,
            bodyLarge: AppTextStyles.bodyLarge,
            bodyMedium: AppTextStyles.bodyMedium,
            bodySmall: AppTextStyles.bodySmall,
            labelLarge: AppTextStyles.labelLarge,
            labelMedium: AppTextStyles.labelMedium,
            labelSmall: AppTextStyles.labelSmall,
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Colors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: Colors.grey,
            elevation: 8,
          ),
        ),
        home: const SplashScreen(),
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const AuthScreen(),
          '/home': (context) {
            final authProvider = context.watch<AuthProvider>();
            final userId = authProvider.user?.uid;

            if (userId != null) {
              return MultiProvider(
                providers: [
                  StreamProvider<ProgressModel>(
                    create: (context) =>
                        Stream.fromFuture(
                          context.read<ProgressProvider>().loadProgress(userId),
                        ).asyncExpand(
                          (_) => context
                              .read<ProgressProvider>()
                              .streamProgress(userId),
                        ),
                    initialData: ProgressModel(
                      completedHuruf: [],
                      lastLearnedHuruf: '',
                      totalTimeHuruf: 0,
                      hurufSubtasksCompleted: <String, Map<String, bool>>{},
                      completedAngka: [],
                      lastLearnedAngka: 0,
                      totalTimeAngka: 0,
                      angkaSubtasksCompleted: <int, Map<String, bool>>{},
                    ),
                  ),
                ],
                child: const HomeScreen(),
              );
            }
            return const AuthScreen();
          },
          '/belajar-huruf': (context) => const BelajarHurufScreen(),
          '/belajar-angka': (context) => const BelajarAngkaScreen(),
          '/quiz-huruf': (context) => const InteractiveWordQuizScreen(),
          '/quiz-angka': (context) => const InteractiveMathQuizScreen(),
          '/progress': (context) => const ProgressScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/laporan-orang-tua': (context) => const LaporanOrangTuaScreen(),
        },
      ),
    );
  }
}
