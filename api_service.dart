import 'dart:io';
import '../constants/app_constants.dart';

// API service — stub for demo mode.
// Replace with real Dio implementation connected to FastAPI backend.

class ApiService {
  static ApiService? _instance;
  static ApiService get instance {
    _instance ??= ApiService._();
    return _instance!;
  }
  ApiService._();

  Future<Map<String, dynamic>> predictSkinDisease({
    required File imageFile,
    required double uvIndex,
    required int aqi,
    required double humidity,
    required double temperature,
    required String skinType,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    // Return mock prediction
    return {
      'disease_name': 'Acne Vulgaris',
      'disease_key': 'acne',
      'confidence': 87.3,
      'severity': 'Moderate',
      'affected_area': 'Face – Forehead & Cheeks',
      'risk_score': 42.0,
    };
  }

  Future<Map<String, dynamic>> getRiskScore({
    required double confidence,
    required double uvIndex,
    required int aqi,
    required double humidity,
    required double temperature,
    required String skinType,
    required String diseaseKey,
    required double outdoorHours,
    required bool hasExistingCondition,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return {'score': 42.0, 'level': 'Moderate', 'color': '#F7B731'};
  }

  Future<Map<String, dynamic>> getRecommendations({
    required String diseaseKey,
    required double confidence,
    required double uvIndex,
    required int aqi,
    required double humidity,
    required double temperature,
    required String skinType,
    required double outdoorHours,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return {'recommendations': []};
  }

  Future<String> sendChatMessage(String message,
      {String sessionId = ''}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return 'Thank you for your question about skin health. Based on current dermatological research, '
        'I recommend maintaining a consistent skincare routine. Would you like to know more?';
  }

  Future<Map<String, dynamic>> getEnvironmentData({
    required double lat,
    required double lon,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return {
      'uv_index': 6.8,
      'aqi': 87,
      'temperature': 32.4,
      'humidity': 68.0,
      'wind_speed': 14.2,
      'rain_probability': 20,
      'weather_description': 'Partly Cloudy',
    };
  }

  Future<Map<String, dynamic>> getReports({int limit = 20}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return {'reports': [], 'total': 0};
  }
}
