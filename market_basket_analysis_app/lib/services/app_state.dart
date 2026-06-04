import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/analysis_result.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'data_service.dart';

class AppState extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DataService _dataService = DataService();

  User? _currentUser;
  List<AnalysisResult> _analysisHistory = [];
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _analyticsOverview = {};
  Map<String, dynamic> _settings = {};

  // Getters
  User? get currentUser => _currentUser;
  List<AnalysisResult> get analysisHistory => _analysisHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic> get analyticsOverview => _analyticsOverview;
  Map<String, dynamic> get settings => _settings;
  ThemeMode get themeMode {
    final theme = _settings['theme'] as String? ?? 'light';
    return theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  // Initialize app state
  Future<void> initialize() async {
    _setLoading(true);
    try {
      _currentUser = await _dataService.getUser();
      _analysisHistory = await _dataService.getAnalysisHistory();
      _settings = await _dataService.getSettings();
      if (_currentUser != null) {
        await _loadAnalyticsOverview();
      }
    } catch (e) {
      _setError('Failed to initialize app: $e');
    } finally {
      _setLoading(false);
    }
  }

  // User management
  Future<void> setUser(User user) async {
    _currentUser = user;
    await _dataService.saveUser(user);
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await _dataService.clearUser();
    notifyListeners();
  }

  // Analysis management
  Future<void> uploadAndAnalyzeFile(dynamic file) async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _apiService.uploadAndAnalyzeFile(file);
      _analysisHistory.insert(0, result);
      await _dataService.saveAnalysisResult(result);
      await _loadAnalyticsOverview();
      notifyListeners();
      print('✅ Analysis completed: ${result.rules.length} rules found');
    } catch (e) {
      print('❌ Analysis failed: $e');
      _setError('Failed to analyze file: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAnalysisHistory() async {
    _setLoading(true);
    _clearError();
    
    try {
      _analysisHistory = await _dataService.getAnalysisHistory();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load analysis history: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshAnalysisHistory() async {
    if (_currentUser == null) return;
    
    _setLoading(true);
    _clearError();
    
    try {
      _analysisHistory = await _apiService.getAnalysisHistory();
      await _dataService.clearAnalysisHistory();
      for (final result in _analysisHistory) {
        await _dataService.saveAnalysisResult(result);
      }
      notifyListeners();
    } catch (e) {
      _setError('Failed to refresh analysis history: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadAnalyticsOverview() async {
    try {
      _analyticsOverview = await _apiService.getAnalyticsOverview();
    } catch (e) {
      // Fallback to local data if API fails
      _analyticsOverview = {
        'total_analyses': _analysisHistory.length,
        'recent_insights': _analysisHistory.take(5).length,
        'top_association': _analysisHistory.isNotEmpty 
            ? _analysisHistory.first.rules.isNotEmpty
                ? _analysisHistory.first.rules.first.description
                : 'No associations found'
            : 'No analyses yet',
      };
    }
  }

  // Settings and profile
  Future<void> setTheme(String theme) async {
    _settings['theme'] = theme;
    await _dataService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateUserProfile({required String name, String? storeName}) async {
    if (_currentUser == null) {
      _currentUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: 'user@example.com',
        storeName: storeName,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
    } else {
      _currentUser = User(
        id: _currentUser!.id,
        name: name,
        email: _currentUser!.email,
        storeName: storeName,
        createdAt: _currentUser!.createdAt,
        lastLoginAt: _currentUser!.lastLoginAt,
      );
    }
    await _dataService.saveUser(_currentUser!);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _analysisHistory = [];
    await _dataService.clearAnalysisHistory();
    await _loadAnalyticsOverview();
    notifyListeners();
  }

  // Utility methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
