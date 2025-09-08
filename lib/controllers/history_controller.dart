import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PredictionHistory {
  final String id;
  final String imagePath;
  final String result;
  final DateTime timestamp;
  final String diseaseTitle;

  PredictionHistory({
    required this.id,
    required this.imagePath,
    required this.result,
    required this.timestamp,
    required this.diseaseTitle,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'imagePath': imagePath,
    'result': result,
    'timestamp': timestamp.toIso8601String(),
    'diseaseTitle': diseaseTitle,
  };

  factory PredictionHistory.fromJson(Map<String, dynamic> json) => PredictionHistory(
    id: json['id'],
    imagePath: json['imagePath'],
    result: json['result'],
    timestamp: DateTime.parse(json['timestamp']),
    diseaseTitle: json['diseaseTitle'],
  );
}

class HistoryController extends ChangeNotifier {
  List<PredictionHistory> _history = [];
  bool _isLoading = false;

  List<PredictionHistory> get history => _history;
  bool get isLoading => _isLoading;

  // Load history from SharedPreferences
  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList('prediction_history') ?? [];
      
      _history = historyJson
          .map((json) => PredictionHistory.fromJson(jsonDecode(json)))
          .toList();
      
      // Sort by timestamp (newest first)
      _history.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save new prediction to history
  Future<void> addPrediction(File image, String result, String diseaseTitle) async {
    try {
      final prediction = PredictionHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imagePath: image.path,
        result: result,
        timestamp: DateTime.now(),
        diseaseTitle: diseaseTitle,
      );

      _history.insert(0, prediction); // Add to beginning
      await _saveHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding prediction: $e');
    }
  }

  // Delete prediction from history
  Future<void> deletePrediction(String id) async {
    try {
      _history.removeWhere((prediction) => prediction.id == id);
      await _saveHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting prediction: $e');
    }
  }

  // Clear all history
  Future<void> clearHistory() async {
    try {
      _history.clear();
      await _saveHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing history: $e');
    }
  }

  // Private method to save history to SharedPreferences
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = _history
          .map((prediction) => jsonEncode(prediction.toJson()))
          .toList();
      
      await prefs.setStringList('prediction_history', historyJson);
    } catch (e) {
      debugPrint('Error saving history: $e');
    }
  }

  // Get statistics
  Map<String, int> getStatistics() {
    final stats = <String, int>{};
    for (final prediction in _history) {
      stats[prediction.result] = (stats[prediction.result] ?? 0) + 1;
    }
    return stats;
  }
}
