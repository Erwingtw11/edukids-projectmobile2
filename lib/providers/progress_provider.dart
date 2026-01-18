import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/progress_model.dart';

class ProgressProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  ProgressModel? _progress;
  bool _isLoading = false;
  String? _error;

  // Getters
  ProgressModel? get progress => _progress;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get progress data
  Future<void> loadProgress(String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _progress = await _firebaseService.getProgress(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Stream progress data for real-time updates
  Stream<ProgressModel> streamProgress(String userId) {
    return _firebaseService.streamProgress(userId).map((progress) {
      _progress = progress;
      notifyListeners();
      return progress;
    });
  }

  /// Update huruf progress
  Future<bool> updateHurufProgress({
    required String userId,
    required String huruf,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.updateHurufProgress(
        userId: userId, 
        huruf: huruf
      );

      // Reload progress
      await loadProgress(userId);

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

  /// Update angka progress
  Future<bool> updateAngkaProgress({
    required String userId,
    required int angka,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.updateAngkaProgress(
        userId: userId, 
        angka: angka
      );

      // Reload progress
      await loadProgress(userId);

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

  /// Get huruf progress percentage
  int getHurufProgressPercentage() {
    if (_progress == null) return 0;
    return _progress!.getHurufProgress();
  }

  /// Get angka progress percentage
  int getAngkaProgressPercentage() {
    if (_progress == null) return 0;
    return _progress!.getAngkaProgress();
  }

  /// Get completed huruf count
  int getCompletedHurufCount() {
    return _progress?.completedHuruf.length ?? 0;
  }

  /// Get completed angka count
  int getCompletedAngkaCount() {
    return _progress?.completedAngka.length ?? 0;
  }

  /// Check if huruf is completed
  bool isHurufCompleted(String huruf) {
    return _progress?.completedHuruf.contains(huruf) ?? false;
  }

  /// Check if angka is completed
  bool isAngkaCompleted(int angka) {
    return _progress?.completedAngka.contains(angka) ?? false;
  }

  /// Update huruf subtask progress
  Future<bool> updateHurufSubtask({
    required String userId,
    required String huruf,
    required String subtask,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.updateHurufSubtask(
        userId: userId,
        huruf: huruf,
        subtask: subtask,
      );

      // Reload progress
      await loadProgress(userId);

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

  /// Update multiple huruf subtasks
  Future<bool> updateMultipleHurufSubtasks({
    required String userId,
    required List<String> letters,
    required String subtask,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.updateMultipleHurufSubtasks(
        userId: userId,
        letters: letters,
        subtask: subtask,
      );

      // Reload progress
      await loadProgress(userId);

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

  /// Update angka subtask progress
  Future<bool> updateAngkaSubtask({
    required String userId,
    required int angka,
    required String subtask,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.updateAngkaSubtask(
        userId: userId,
        angka: angka,
        subtask: subtask,
      );

      // Reload progress
      await loadProgress(userId);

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

  /// Update multiple angka subtasks
  Future<bool> updateMultipleAngkaSubtasks({
    required String userId,
    required List<int> numbers,
    required String subtask,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firebaseService.updateMultipleAngkaSubtasks(
        userId: userId,
        numbers: numbers,
        subtask: subtask,
      );

      // Reload progress
      await loadProgress(userId);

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
