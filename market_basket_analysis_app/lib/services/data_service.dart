import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/analysis_result.dart';
import '../models/user.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  static const String _userKey = 'user_data';
  static const String _analysisHistoryKey = 'analysis_history';
  static const String _settingsKey = 'app_settings';

  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  Future<void> saveAnalysisResult(AnalysisResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getAnalysisHistory();
    history.insert(0, result); // Add to beginning
    
    // Keep only last 50 analyses
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }
    
    final historyJson = history.map((r) => r.toJson()).toList();
    await prefs.setString(_analysisHistoryKey, jsonEncode(historyJson));
  }

  Future<List<AnalysisResult>> getAnalysisHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_analysisHistoryKey);
    if (historyJson != null) {
      final List<dynamic> data = jsonDecode(historyJson);
      return data.map((json) => AnalysisResult.fromJson(json)).toList();
    }
    return [];
  }

  Future<void> clearAnalysisHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_analysisHistoryKey);
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  Future<Map<String, dynamic>> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString(_settingsKey);
    if (settingsJson != null) {
      return Map<String, dynamic>.from(jsonDecode(settingsJson));
    }
    return {
      'min_support': 0.01,
      'min_confidence': 0.5,
      'max_rules': 100,
      'theme': 'light',
    };
  }

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
