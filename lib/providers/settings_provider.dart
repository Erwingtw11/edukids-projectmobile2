import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class SettingsProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  bool _musicEnabled = true;
  bool _soundEffectsEnabled = true;
  String _theme = 'light';
  bool _isLoading = false;
  String? _error;

  // Getters
  bool get musicEnabled => _musicEnabled;
  bool get soundEffectsEnabled => _soundEffectsEnabled;
  String get theme => _theme;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load settings from Firebase
  Future<void> loadSettings(String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final settings = await _firebaseService.getSettings(userId);
      _musicEnabled = settings['musicEnabled'] ?? true;
      _soundEffectsEnabled = settings['soundEffectsEnabled'] ?? true;
      _theme = settings['theme'] ?? 'light';

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggle music
  Future<void> toggleMusic(String userId) async {
    try {
      _musicEnabled = !_musicEnabled;
      notifyListeners();

      await _firebaseService.updateSettings(
        userId: userId,
        musicEnabled: _musicEnabled,
      );
    } catch (e) {
      _error = e.toString();
      _musicEnabled = !_musicEnabled; // Revert on error
      notifyListeners();
    }
  }

  /// Toggle sound effects
  Future<void> toggleSoundEffects(String userId) async {
    try {
      _soundEffectsEnabled = !_soundEffectsEnabled;
      notifyListeners();

      await _firebaseService.updateSettings(
        userId: userId,
        soundEffectsEnabled: _soundEffectsEnabled,
      );
    } catch (e) {
      _error = e.toString();
      _soundEffectsEnabled = !_soundEffectsEnabled; // Revert on error
      notifyListeners();
    }
  }

  /// Change theme
  Future<void> changeTheme(String userId, String newTheme) async {
    try {
      _theme = newTheme;
      notifyListeners();

      await _firebaseService.updateSettings(
        userId: userId,
        theme: newTheme
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
