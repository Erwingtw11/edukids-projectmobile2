import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  // State variables
  User? _user;
  UserModel? _userModel;
  
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;

  // Getters
  User? get user => _user;
  UserModel? get userModel => _userModel;
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;

  /// Constructor - listen to auth state changes
  AuthProvider() {
    _initializeAuthStateListener();
  }

  /// Initialize auth state listener
  void _initializeAuthStateListener() {
    _firebaseService.authStateChanges().listen((User? user) {
      _user = user;
      _isAuthenticated = user != null;
      if (user != null) {
        _loadUserProfile(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  /// Load user profile from Firestore
  Future<void> _loadUserProfile(String userId) async {
    try {
      _userModel = await _firebaseService.getUserProfile(userId);
      notifyListeners();
    } catch (e) {
      if (e.toString().contains('tidak ditemukan') || e.toString().contains('not found')) {
         print('⚠️ Profil tidak ditemukan, membuat profil default baru...');
          try {
            final displayName = FirebaseAuth.instance.currentUser?.displayName ?? 'User';
            await _firebaseService.createUserProfile(
              userId: userId,
              name: displayName,
              age: 5, // Default age
            );
            // Retry loading
            await _loadUserProfile(userId);
            return;
          } catch (recoveryError) {
             print('❌ Gagal recovery profil: $recoveryError');
             _error = 'Gagal memuat profil: $e';
             notifyListeners();
             return;
          }
      }
      _error = e.toString();
      notifyListeners();
    }
  }


  /// Register with email and password
  Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required int age,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Validate input
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        _error = 'Semua field harus diisi.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (password.length < 6) {
        _error = 'Password minimal 6 karakter.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Register user
      final userCredential = await _firebaseService.registerWithEmail(
        email: email,
        password: password,
      );

      // Create user profile in Firestore
      if (userCredential.user != null) {
        try {
          await _firebaseService.createUserProfile(
            userId: userCredential.user!.uid,
            name: name,
            age: age,
          );
          // Load user profile
          await _loadUserProfile(userCredential.user!.uid);
        } catch (firestoreError) {
          // If profile creation fails, delete the auth user to prevent orphaned accounts
          try {
            await userCredential.user?.delete();
          } catch (_) {}
          _error = 'Gagal membuat profil: $firestoreError';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login with email and password
  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Validate input
      if (email.isEmpty || password.isEmpty) {
        _error = 'Email dan password harus diisi.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final userCredential = await _firebaseService.loginWithEmail(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        try {
          await _loadUserProfile(userCredential.user!.uid);
        } catch (profileError) {
          // Profile load failed, but user is authenticated
          print('Error loading profile: $profileError');
          _error = 'Profil tidak ditemukan. Hubungi support.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login with Google
  Future<bool> loginWithGoogle() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final userCredential = await _firebaseService.loginWithGoogle();

      if (userCredential?.user != null) {
        // Check if user profile exists, if not create it
        try {
          await _loadUserProfile(userCredential!.user!.uid);
        } catch (e) {
          // Profile doesn't exist, create it with default values
          await _firebaseService.createUserProfile(
            userId: userCredential!.user!.uid,
            name: userCredential.user!.displayName ?? 'User',
            age: 5,
          );
          await _loadUserProfile(userCredential.user!.uid);
        }
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firebaseService.logout();

      _user = null;
      _userModel = null;
      _isAuthenticated = false;
      _error = null;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      if (email.isEmpty) {
        _error = 'Email harus diisi.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _firebaseService.resetPassword(email);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update user profile
  Future<bool> updateUserProfile({String? name, int? age, String? avatar}) async {
    if (_user == null) return false;

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.updateUserProfile(
        userId: _user!.uid,
        name: name,
        age: age,
        avatar: avatar,
      );

      // Reload profile
      await _loadUserProfile(_user!.uid);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
