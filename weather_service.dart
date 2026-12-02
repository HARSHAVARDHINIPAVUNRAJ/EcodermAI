import '../models/weather_model.dart';

// Weather service — returns mock data in demo mode.
// Replace with real OpenWeatherMap API calls in production.

class WeatherService {
  static final WeatherService _instance = WeatherService._();
  factory WeatherService() => _instance;
  WeatherService._();

  WeatherModel? _cachedWeather;

  Future<WeatherModel> getWeather({
    required double lat,
    required double lon,
  }) async {
    if (_cachedWeather != null) return _cachedWeather!;
    await Future.delayed(const Duration(milliseconds: 500));
    _cachedWeather = WeatherModel.mock();
    return _cachedWeather!;
  }

  void clearCache() => _cachedWeather = null;
}
