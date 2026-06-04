class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:5000/api';
  static const String uploadEndpoint = '/upload';
  static const String analysisEndpoint = '/analyze';
  static const String resultsEndpoint = '/results';
  static const String historyEndpoint = '/history';
  
  // App Configuration
  static const String appName = 'Market Basket Analysis';
  static const String appVersion = '1.0.0';
  
  // File Configuration
  static const List<String> allowedFileTypes = ['.csv', '.xlsx', '.xls'];
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  
  // Analysis Configuration
  static const double defaultMinSupport = 0.005;
  static const double defaultMinConfidence = 0.3;
  static const int defaultMaxRules = 100;
  
  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double cardRadius = 12.0;
  static const double buttonRadius = 8.0;
  
  // Colors
  static const int primaryColor = 0xFF2196F3;
  static const int secondaryColor = 0xFF4CAF50;
  static const int accentColor = 0xFFFF9800;
  static const int errorColor = 0xFFF44336;
  static const int successColor = 0xFF4CAF50;
  static const int warningColor = 0xFFFF9800;
}
