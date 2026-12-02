class WeatherModel {
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double windSpeed;
  final int rainProbability;
  final String description;
  final String icon;
  final double uvIndex;
  final int aqi;
  final double pm25;
  final double pm10;
  final double ozone;
  final double no2;
  final double co;
  final DateTime fetchedAt;

  const WeatherModel({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.rainProbability,
    required this.description,
    required this.icon,
    required this.uvIndex,
    required this.aqi,
    required this.pm25,
    required this.pm10,
    required this.ozone,
    required this.no2,
    required this.co,
    required this.fetchedAt,
  });

  factory WeatherModel.fromJson({
    required Map<String, dynamic> weatherData,
    required Map<String, dynamic> uvData,
    required Map<String, dynamic> aqiData,
  }) {
    final main = weatherData['main'] as Map? ?? {};
    final wind = weatherData['wind'] as Map? ?? {};
    final weatherList = weatherData['weather'] as List? ?? [];
    final desc = weatherList.isNotEmpty
        ? weatherList[0]['description'] as String? ?? 'Clear'
        : 'Clear';
    final iconCode = weatherList.isNotEmpty
        ? weatherList[0]['icon'] as String? ?? '01d'
        : '01d';

    final aqiList = aqiData['list'] as List? ?? [];
    final aqiItem = aqiList.isNotEmpty ? aqiList[0] as Map : {};
    final components = aqiItem['components'] as Map? ?? {};
    final aqiIndex = (aqiItem['main'] as Map?)?['aqi'] as int? ?? 1;

    return WeatherModel(
      temperature: (main['temp'] as num? ?? 25).toDouble(),
      feelsLike: (main['feels_like'] as num? ?? 25).toDouble(),
      humidity: (main['humidity'] as num? ?? 50).toDouble(),
      windSpeed: ((wind['speed'] as num? ?? 0) * 3.6), // m/s → km/h
      rainProbability: ((weatherData['pop'] as num? ?? 0) * 100).toInt(),
      description:
          desc[0].toUpperCase() + desc.substring(1),
      icon: iconCode,
      uvIndex: (uvData['value'] as num? ?? 0).toDouble(),
      aqi: _aqiIndexToValue(aqiIndex),
      pm25: (components['pm2_5'] as num? ?? 0).toDouble(),
      pm10: (components['pm10'] as num? ?? 0).toDouble(),
      ozone: (components['o3'] as num? ?? 0).toDouble(),
      no2: (components['no2'] as num? ?? 0).toDouble(),
      co: (components['co'] as num? ?? 0) / 1000,
      fetchedAt: DateTime.now(),
    );
  }

  static int _aqiIndexToValue(int index) {
    // OpenWeatherMap AQI 1–5 → approximate US AQI
    switch (index) {
      case 1: return 25;
      case 2: return 75;
      case 3: return 125;
      case 4: return 175;
      case 5: return 250;
      default: return 50;
    }
  }

  factory WeatherModel.mock() => WeatherModel(
        temperature: 32.4,
        feelsLike: 30.2,
        humidity: 68,
        windSpeed: 14.2,
        rainProbability: 20,
        description: 'Partly Cloudy',
        icon: '02d',
        uvIndex: 6.8,
        aqi: 87,
        pm25: 24.8,
        pm10: 48.3,
        ozone: 88.0,
        no2: 32.1,
        co: 0.6,
        fetchedAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'temperature': temperature,
        'feelsLike': feelsLike,
        'humidity': humidity,
        'windSpeed': windSpeed,
        'rainProbability': rainProbability,
        'description': description,
        'icon': icon,
        'uvIndex': uvIndex,
        'aqi': aqi,
        'pm25': pm25,
        'pm10': pm10,
        'ozone': ozone,
        'no2': no2,
        'co': co,
        'fetchedAt': fetchedAt.toIso8601String(),
      };
}
