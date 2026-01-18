import 'dart:core';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../models/progress_model.dart';
import '../models/quiz_model.dart';

/// Firebase Service - handles all Firebase operations
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();

  factory FirebaseService() {
    return _instance;
  }

  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ==================== AUTHENTICATION ====================

  /// Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // ==================== USER PROFILE ====================

  /// Stream of auth state changes
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  /// Register with email and password
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Login with email and password
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Login with Google with retry logic
  Future<UserCredential?> loginWithGoogle() async {
    return _retryOperation(
      operation: () async {
        try {
          // Configure GoogleSignIn for better account selection
          final GoogleSignIn googleSignIn = GoogleSignIn(
            scopes: ['email', 'profile'],
          );

          // Sign out first to ensure clean state
          await googleSignIn.signOut();

          final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

          if (googleUser == null) {
            // User cancelled the sign-in
            return null;
          }

          final GoogleSignInAuthentication googleAuth =
              await googleUser.authentication;

          if (googleAuth.accessToken == null || googleAuth.idToken == null) {
            throw 'Gagal mendapatkan token autentikasi dari Google.';
          }

          final credential = GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          );

          return await _auth.signInWithCredential(credential);
        } catch (e) {
          // Handle specific Google Sign-In errors
          if (e.toString().contains('network') ||
              e.toString().contains('connection') ||
              e.toString().contains('I/O error') ||
              e.toString().contains('reset by peer')) {
            throw 'Koneksi internet bermasalah. Periksa koneksi dan coba lagi.';
          } else if (e.toString().contains('sign_in_cancelled') ||
              e.toString().contains('cancelled')) {
            // User cancelled, don't show as error
            return null;
          } else if (e.toString().contains('sign_in_failed')) {
            throw 'Gagal masuk dengan Google. Coba lagi atau gunakan email/password.';
          }
          throw 'Gagal login dengan Google: $e';
        }
      },
      operationName: 'loginWithGoogle',
      maxRetries: 2,
      initialDelay: const Duration(seconds: 2),
    );
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Gagal logout: $e';
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Gagal mengirim email reset: $e';
    }
  }

  // ==================== USER PROFILE ====================

  /// Create user profile in Firestore (first time registration)
  Future<void> createUserProfile({
    required String userId,
    required String name,
    required int age,
  }) async {
    return _retryOperation(
      operation: () async {
        print('🔧 Creating profile for userId: $userId');

        // Step 1: Create user document with profile at root level (NOT nested)
        print('🔧 Step 1: Creating user document...');
        await _firestore.collection('users').doc(userId).set({
          'name': name,
          'age': age,
          'avatar': 'default',
          'createdAt': Timestamp.now(),
        });
        print('✅ User document created');

        // Step 2: Initialize progress subcollections
        print('🔧 Step 2: Creating progress/huruf...');
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('progress')
            .doc('huruf')
            .set({
              'completed': [],
              'lastLearned': '',
              'totalTime': 0,
              'subtasksCompleted': {},
            });
        print('✅ Progress huruf created');

        print('🔧 Step 3: Creating progress/angka...');
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('progress')
            .doc('angka')
            .set({
              'completed': [],
              'lastLearned': 0,
              'totalTime': 0,
              'subtasksCompleted': {},
            });
        print('✅ Progress angka created');

        // Step 3: Initialize quiz stats
        print('🔧 Step 4: Creating quiz stats...');
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('quiz')
            .doc('stats')
            .set({
              'totalQuizzes': 0,
              'correctAnswers': 0,
              'wrongAnswers': 0,
              'highScore': 0,
              'quizHistory': [],
            });
        print('✅ Quiz stats created');

        // Step 4: Initialize achievements
        print('🔧 Step 5: Creating achievements...');
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('achievements')
            .doc('stats')
            .set({
              'badges': [],
              'streak': 0,
              'lastActivityDate': Timestamp.now(),
            });
        print('✅ Achievements created');

        // Step 5: Initialize settings
        print('🔧 Step 6: Creating settings...');
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('settings')
            .doc('preferences')
            .set({
              'musicEnabled': true,
              'soundEffectsEnabled': true,
              'theme': 'light',
            });
        print('✅ Settings created');

        print('✅ Profile creation completed for $userId');
      },
      operationName: 'createUserProfile',
      maxRetries: 3,
    );
  }

  /// Get user profile with retry logic
  Future<UserModel> getUserProfile(String userId) async {
    return _retryOperation(
      operation: () async {
        print('🔧 Getting profile for userId: $userId');
        final doc = await _firestore.collection('users').doc(userId).get();

        if (!doc.exists) {
           // If main profile missing, auto-create it (healing)
           // But we need name/age. Ideally AuthProvider handles this.
           // For now, throw to trigger healing in AuthProvider
           throw 'Profil pengguna tidak ditemukan';
        }

        print('✅ Profile found: ${doc.data()}');
        return UserModel.fromFirestore(doc);
      },
      operationName: 'getUserProfile',
    );
  }

  /// Stream user profile for real-time updates
  Stream<UserModel> streamUserProfile(String userId) {
    return _firestore.collection('users').doc(userId)
        .snapshots()
        .map((doc) => UserModel.fromFirestore(doc));
  }

  /// Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    int? age,
    String? avatar,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (age != null) updateData['age'] = age;
      if (avatar != null) updateData['avatar'] = avatar;

      await _firestore.collection('users').doc(userId).update(updateData);
    } catch (e) {
      throw 'Gagal update profil: $e';
    }
  }

  // ==================== PROGRESS ====================

  // ==================== PROGRESS ====================

  /// Get progress data
  Future<ProgressModel> getProgress(String userId) async {
    try {
      final userDoc = _firestore.collection('users').doc(userId);
      final hurufDoc = await userDoc
          .collection('progress')
          .doc('huruf')
          .get();

      final angkaDoc = await userDoc
          .collection('progress')
          .doc('angka')
          .get();

      return ProgressModel.fromFirestore(
        hurufDoc: hurufDoc,
        angkaDoc: angkaDoc,
      );
    } catch (e) {
      throw 'Gagal mengambil progress: $e';
    }
  }

  /// Stream progress data for real-time updates
  Stream<ProgressModel> streamProgress(String userId) {
    final controller = StreamController<ProgressModel>();
    final userDoc = _firestore.collection('users').doc(userId);
    
    DocumentSnapshot? lastHuruf;
    DocumentSnapshot? lastAngka;

    void emitIfReady() {
      if (lastHuruf != null && lastAngka != null) {
        try {
          controller.add(ProgressModel.fromFirestore(
            hurufDoc: lastHuruf!,
            angkaDoc: lastAngka!,
          ));
        } catch (e) {
          controller.addError(e);
        }
      }
    }

    final subHuruf = userDoc
        .collection('progress')
        .doc('huruf')
        .snapshots()
        .listen((doc) {
      lastHuruf = doc;
      emitIfReady();
    }, onError: (e) => controller.addError(e));

    final subAngka = userDoc
        .collection('progress')
        .doc('angka')
        .snapshots()
        .listen((doc) {
      lastAngka = doc;
      emitIfReady();
    }, onError: (e) => controller.addError(e));

    controller.onCancel = () {
      subHuruf.cancel();
      subAngka.cancel();
    };

    return controller.stream;
  }

  /// Update huruf progress
  Future<void> updateHurufProgress({
    required String userId,
    required String huruf,
  }) async {
    try {
      await _firestore.collection('users').doc(userId)
          .collection('progress')
          .doc('huruf')
          .set({
            'completed': FieldValue.arrayUnion([huruf]),
            'lastLearned': huruf,
            'totalTime': FieldValue.increment(1),
          }, SetOptions(merge: true));

      // Update activity timestamp
      await _updateActivity(userId);
    } catch (e) {
      throw 'Gagal update progress huruf: $e';
    }
  }

  /// Update angka progress
  Future<void> updateAngkaProgress({
    required String userId,
    required int angka,
  }) async {
    try {
      await _firestore.collection('users').doc(userId)
          .collection('progress')
          .doc('angka')
          .set({
            'completed': FieldValue.arrayUnion([angka]),
            'lastLearned': angka,
            'totalTime': FieldValue.increment(1),
          }, SetOptions(merge: true));

      // Update activity timestamp
      await _updateActivity(userId);
    } catch (e) {
      throw 'Gagal update progress angka: $e';
    }
  }

  /// Update huruf subtask progress
  Future<void> updateHurufSubtask({
    required String userId,
    required String huruf,
    required String subtask,
  }) async {
    try {
      await _firestore.collection('users').doc(userId)
          .collection('progress')
          .doc('huruf')
          .set({
            'subtasksCompleted': {
              huruf: {
                subtask: true,
              }
            }
          }, SetOptions(merge: true));

      // Update activity timestamp
      await _updateActivity(userId);
    } catch (e) {
      // If document doesn't exist, update will fail. But it's initialized during registration.
      // However, to be safe, we can use set with merge if we use a different structure,
      // but update with dot notation is specifically for this case.
      throw 'Gagal update subtask huruf: $e';
    }
  }

  /// Update multiple huruf subtasks in a single operation
  Future<void> updateMultipleHurufSubtasks({
    required String userId,
    required List<String> letters,
    required String subtask,
  }) async {
    try {
      final updates = <String, dynamic>{};
      for (final huruf in letters) {
        updates['subtasksCompleted.$huruf.$subtask'] = true;
      }
      
      await _firestore.collection('users').doc(userId)
          .collection('progress')
          .doc('huruf')
          .set(updates, SetOptions(merge: true));

      // Update activity timestamp
      await _updateActivity(userId);
    } catch (e) {
      throw 'Gagal update multiple subtask huruf: $e';
    }
  }

  /// Update angka subtask progress
  Future<void> updateAngkaSubtask({
    required String userId,
    required int angka,
    required String subtask,
  }) async {
    try {
      await _firestore.collection('users').doc(userId)
          .collection('progress')
          .doc('angka')
          .set({
            'subtasksCompleted': {
              angka.toString(): {
                subtask: true,
              }
            }
          }, SetOptions(merge: true));

      // Update activity timestamp
      await _updateActivity(userId);
    } catch (e) {
      throw 'Gagal update subtask angka: $e';
    }
  }

  /// Update multiple angka subtasks in a single operation
  Future<void> updateMultipleAngkaSubtasks({
    required String userId,
    required List<int> numbers,
    required String subtask,
  }) async {
    try {
      final updates = <String, dynamic>{};
      for (final angka in numbers) {
        updates['subtasksCompleted.${angka.toString()}.$subtask'] = true;
      }
      
      await _firestore.collection('users').doc(userId)
          .collection('progress')
          .doc('angka')
          .set(updates, SetOptions(merge: true));

      // Update activity timestamp
      await _updateActivity(userId);
    } catch (e) {
      throw 'Gagal update multiple subtask angka: $e';
    }
  }

  // ==================== QUIZ ====================

  /// Get quiz stats
  Future<QuizStatsModel> getQuizStats(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId)
          .collection('quiz')
          .doc('stats')
          .get();

      if (!doc.exists) {
        return QuizStatsModel(
          totalQuizzes: 0,
          correctAnswers: 0,
          wrongAnswers: 0,
          highScore: 0,
          quizHistory: [],
        );
      }

      return QuizStatsModel.fromFirestore(doc);
    } catch (e) {
      throw 'Gagal mengambil stats quiz: $e';
    }
  }

  /// Stream quiz stats for real-time updates
  Stream<QuizStatsModel> streamQuizStats(String userId) {
    return _firestore.collection('users').doc(userId)
        .collection('quiz')
        .doc('stats')
        .snapshots()
        .map((doc) => QuizStatsModel.fromFirestore(doc));
  }

  /// Save quiz result
  Future<void> saveQuizResult({
    required String userId,
    required QuizResultModel result,
  }) async {
    try {
      final int correctCount = result.correctAnswers;
      final int totalCount = result.totalQuestions;
      final int score = ((correctCount / totalCount) * 100).toInt();

      final currentStats = await getQuizStats(userId);
      final newHighScore = score > currentStats.highScore
          ? score
          : currentStats.highScore;

      await _firestore.collection('users').doc(userId)
          .collection('quiz')
          .doc('stats')
          .update({
            'totalQuizzes': FieldValue.increment(1),
            'correctAnswers': FieldValue.increment(correctCount),
            'wrongAnswers': FieldValue.increment(totalCount - correctCount),
            'highScore': newHighScore,
            'quizHistory': FieldValue.arrayUnion([result.toJson()]),
          });

      // Update activity timestamp
      await _updateActivity(userId);
    } catch (e) {
      throw 'Gagal menyimpan hasil quiz: $e';
    }
  }

  // ==================== ACHIEVEMENTS ====================

  // ==================== ACHIEVEMENTS ====================

  /// Get achievements
  Future<Map<String, dynamic>> getAchievements(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId)
          .collection('achievements')
          .doc('stats')
          .get();

      if (!doc.exists) {
        return {'badges': [], 'streak': 0, 'lastActivityDate': DateTime.now()};
      }

      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      throw 'Gagal mengambil achievements: $e';
    }
  }

  /// Update streak
  Future<void> updateStreak(String userId) async {
    try {
      final achievements = await getAchievements(userId);
      final lastActivity = (achievements['lastActivityDate'] as Timestamp)
          .toDate();
      final today = DateTime.now();

      int dayDiff = today.difference(lastActivity).inDays;

      if (dayDiff == 1) {
        // Continue streak
        await _firestore.collection('users').doc(userId)
            .collection('achievements')
            .doc('stats')
            .update({'streak': FieldValue.increment(1)});
      } else if (dayDiff > 1) {
        // Reset streak
        await _firestore.collection('users').doc(userId)
            .collection('achievements')
            .doc('stats')
            .update({'streak': 1});
      }
    } catch (e) {
      // Silent fail for streak update
      print('Gagal update streak: $e');
    }
  }

  // ==================== SETTINGS ====================

  /// Get settings
  Future<Map<String, dynamic>> getSettings(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId)
          .collection('settings')
          .doc('preferences')
          .get();

      if (!doc.exists) {
        return {
          'musicEnabled': true,
          'soundEffectsEnabled': true,
          'theme': 'light',
        };
      }

      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      throw 'Gagal mengambil pengaturan: $e';
    }
  }

  /// Update settings
  Future<void> updateSettings({
    required String userId,
    bool? musicEnabled,
    bool? soundEffectsEnabled,
    String? theme,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (musicEnabled != null) updateData['musicEnabled'] = musicEnabled;
      if (soundEffectsEnabled != null) {
        updateData['soundEffectsEnabled'] = soundEffectsEnabled;
      }
      if (theme != null) updateData['theme'] = theme;

      await _firestore.collection('users').doc(userId)
          .collection('settings')
          .doc('preferences')
          .set(updateData, SetOptions(merge: true));
    } catch (e) {
      throw 'Gagal update pengaturan: $e';
    }
  }

  // ==================== PRIVATE HELPERS ====================

  /// Update last activity timestamp and check streak
  Future<void> _updateActivity(String userId) async {
    try {
      await _firestore.collection('users').doc(userId)
          .collection('achievements')
          .doc('stats')
          .set({'lastActivityDate': Timestamp.now()}, SetOptions(merge: true));

      // Check and update streak
      await updateStreak(userId);
    } catch (e) {
      // Silent fail
      print('Error updating activity: $e');
    }
  }

  /// Retry operation with exponential backoff for transient errors
  Future<T> _retryOperation<T>({
    required Future<T> Function() operation,
    required String operationName,
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
  }) async {
    int attempt = 0;
    Duration delay = initialDelay;

    while (attempt < maxRetries) {
      try {
        return await operation();
      } catch (e) {
        attempt++;
        print('❌ Attempt $attempt failed for $operationName: $e');

        // Check if it's a transient error that should be retried
        if (_isTransientError(e) && attempt < maxRetries) {
          print('⏳ Retrying $operationName in ${delay.inSeconds} seconds...');
          await Future.delayed(delay);
          delay *= 2; // Exponential backoff
        } else {
          // Re-throw the error if it's not transient or max retries reached
          rethrow;
        }
      }
    }

    throw 'Max retries exceeded for $operationName';
  }

  /// Check if an error is transient and should be retried
  bool _isTransientError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('unavailable') ||
        errorString.contains('deadline-exceeded') ||
        errorString.contains('resource-exhausted') ||
        errorString.contains('internal') ||
        errorString.contains('cancelled') ||
        errorString.contains('network') ||
        errorString.contains('connection') ||
        errorString.contains('i/o error') ||
        errorString.contains('reset by peer');
  }

  /// Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login atau gunakan email lain.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
        return 'Email tidak ditemukan. Silakan daftar terlebih dahulu.';
      case 'wrong-password':
        return 'Password salah. Coba lagi atau gunakan "Lupa Password".';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan login. Coba lagi nanti.';
      case 'operation-not-allowed':
        return 'Operasi tidak diizinkan. Hubungi support.';
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Email atau password salah. Coba lagi.';
      default:
        return 'Terjadi kesalahan: ${e.message ?? "Tidak diketahui"}';
    }
  }
}
