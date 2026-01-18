// App constants

/// List of letters A-Z
const List<String> hurufList = [
  'A',
  'B',
  'C',
  'D',
  'E',
  'F',
  'G',
  'H',
  'I',
  'J',
  'K',
  'L',
  'M',
  'N',
  'O',
  'P',
  'Q',
  'R',
  'S',
  'T',
  'U',
  'V',
  'W',
  'X',
  'Y',
  'Z',
];

/// List of numbers 0-9
const List<int> angkaList = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];

/// Letter examples and descriptions in Indonesian
const Map<String, String> hurufExamples = {
  'A': 'Apel',
  'B': 'Bola',
  'C': 'Cicak',
  'D': 'Drum',
  'E': 'Ekor',
  'F': 'Frog',
  'G': 'Gajah',
  'H': 'Helm',
  'I': 'Ikan',
  'J': 'Jerapah',
  'K': 'Kunci',
  'L': 'Lemon',
  'M': 'Mobil',
  'N': 'Nanas',
  'O': 'Orang',
  'P': 'Palu',
  'Q': 'Queen',
  'R': 'Roti',
  'S': 'Semut',
  'T': 'Topi',
  'U': 'Ular',
  'V': 'Violin',
  'W': 'Wajan',
  'X': 'Xylophone',
  'Y': 'Yoga',
  'Z': 'Zebra',
};

/// Number names in Indonesian
const Map<int, String> angkaNames = {
  0: 'Nol',
  1: 'Satu',
  2: 'Dua',
  3: 'Tiga',
  4: 'Empat',
  5: 'Lima',
  6: 'Enam',
  7: 'Tujuh',
  8: 'Delapan',
  9: 'Sembilan',
};

/// Achievement badge names
const Map<String, String> badges = {
  'huruf_master': '🏆 Master Huruf',
  'angka_master': '🏆 Master Angka',
  'quiz_pro': '⭐ Quiz Pro',
  'streak_7': '🎯 Konsisten (7 Hari)',
  'speed_demon': '⚡ Kecepatan',
  'quiz_champion': '👑 Quiz Champion',
};

/// Age range for registration
const List<int> ageRange = [3, 4, 5, 6, 7, 8, 9, 10];

/// Quiz configuration
const int quizQuestionsPerSession = 10;
const int quizPassScore = 70; // percentage

/// Duration for animations
const Duration shortAnimationDuration = Duration(milliseconds: 300);
const Duration mediumAnimationDuration = Duration(milliseconds: 500);
const Duration longAnimationDuration = Duration(milliseconds: 1000);

/// Firestore collection names
const String usersCollection = 'users';
const String progressCollection = 'progress';
const String quizCollection = 'quiz';
const String achievementsCollection = 'achievements';
