import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../constants/app_constants.dart';
import '../models/analysis_result.dart';
import '../models/association_rule.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Add interceptors for logging and error handling
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print(obj),
    ));
  }

  Future<AnalysisResult> uploadAndAnalyzeFile(PlatformFile file) async {
    try {
      final multipartFile = kIsWeb
          ? MultipartFile.fromBytes(
              file.bytes!,
              filename: file.name,
            )
          : await MultipartFile.fromFile(
              file.path!,
              filename: file.name,
            );

      FormData formData = FormData.fromMap({
        'file': multipartFile,
        'min_support': AppConstants.defaultMinSupport,
        'min_confidence': AppConstants.defaultMinConfidence,
        'max_rules': AppConstants.defaultMaxRules,
      });

      print('📤 Uploading file: ${file.name}');
      Response response = await _dio.post(
        AppConstants.uploadEndpoint,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response data: ${response.data}');

      if (response.statusCode == 200) {
        final result = AnalysisResult.fromJson(response.data);
        print('✅ Analysis result parsed: ${result.rules.length} rules');
        return result;
      } else {
        throw Exception('Failed to analyze file: ${response.statusMessage}');
      }
    } catch (e) {
      print('❌ Upload error: $e');
      throw Exception('Error uploading file: $e');
    }
  }

  Future<List<AnalysisResult>> getAnalysisHistory() async {
    try {
      Response response = await _dio.get(AppConstants.historyEndpoint);
      
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => AnalysisResult.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch analysis history: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('Error fetching analysis history: $e');
    }
  }

  Future<AnalysisResult> getAnalysisResult(String analysisId) async {
    try {
      Response response = await _dio.get('${AppConstants.resultsEndpoint}/$analysisId');
      
      if (response.statusCode == 200) {
        return AnalysisResult.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch analysis result: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('Error fetching analysis result: $e');
    }
  }

  Future<List<AssociationRule>> getTopRules(String analysisId) async {
    try {
      Response response = await _dio.get('${AppConstants.resultsEndpoint}/$analysisId/top-rules');
      
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => AssociationRule.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch top rules: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('Error fetching top rules: $e');
    }
  }

  Future<Map<String, dynamic>> getAnalyticsOverview() async {
    try {
      Response response = await _dio.get('/analytics/overview');
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to fetch analytics overview: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('Error fetching analytics overview: $e');
    }
  }
}
