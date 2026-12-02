class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────────────────────────
  static const String appName = 'EcoDerm AI';
  static const String appTagline = 'Intelligent Skin Health & Environmental Risk';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.ecoderm.ai';

  // ── API Keys (replace with real keys in production via env) ───────────────
  static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  static const String googlePlacesApiKey = 'YOUR_GOOGLE_PLACES_API_KEY';
  static const String openAqApiKey = 'YOUR_OPENAQ_API_KEY';
  static const String backendBaseUrl = 'http://localhost:8000';

  // ── API Endpoints ─────────────────────────────────────────────────────────
  static const String apiVersion = '/api/v1';
  static const String predictEndpoint = '$apiVersion/predict';
  static const String riskScoreEndpoint = '$apiVersion/risk-score';
  static const String recommendationsEndpoint = '$apiVersion/recommendations';
  static const String chatEndpoint = '$apiVersion/chat';
  static const String reportsEndpoint = '$apiVersion/reports';

  // ── Weather API ───────────────────────────────────────────────────────────
  static const String weatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String uvIndexUrl = 'https://api.openweathermap.org/data/2.5/uvi';
  static const String airPollutionUrl =
      'https://api.openweathermap.org/data/2.5/air_pollution';

  // ── Firebase Collections ──────────────────────────────────────────────────
  static const String usersCollection = 'users';
  static const String predictionsCollection = 'predictions';
  static const String reportsCollection = 'reports';
  static const String doctorsCollection = 'doctors';
  static const String chatHistoryCollection = 'chat_history';
  static const String notificationsCollection = 'notifications';
  static const String environmentCollection = 'environment_data';

  // ── Storage Paths ─────────────────────────────────────────────────────────
  static const String skinImagesPath = 'skin_images';
  static const String profileImagesPath = 'profile_images';
  static const String reportsPath = 'reports';

  // ── SharedPreferences Keys ────────────────────────────────────────────────
  static const String prefThemeMode = 'theme_mode';
  static const String prefOnboarded = 'onboarded';
  static const String prefUserId = 'user_id';
  static const String prefLanguage = 'language';
  static const String prefNotifications = 'notifications_enabled';
  static const String prefLocationPermission = 'location_permission';
  static const String prefLastRiskScore = 'last_risk_score';
  static const String prefLastSyncTime = 'last_sync_time';
  static const String prefFavoriteDoctors = 'favorite_doctors';

  // ── Animation Durations ───────────────────────────────────────────────────
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  static const Duration splashDuration = Duration(milliseconds: 2800);
  static const Duration pageFadeDuration = Duration(milliseconds: 300);

  // ── Risk Score Thresholds ─────────────────────────────────────────────────
  static const double riskLowMax = 25;
  static const double riskModerateMax = 50;
  static const double riskHighMax = 75;
  static const double riskVeryHighMin = 76;
  static const double autoFindDoctorThreshold = 70;

  // ── UV Index Levels ───────────────────────────────────────────────────────
  static const double uvLowMax = 2;
  static const double uvModerateMax = 5;
  static const double uvHighMax = 7;
  static const double uvVeryHighMax = 10;

  // ── AQI Levels ────────────────────────────────────────────────────────────
  static const int aqiGoodMax = 50;
  static const int aqiModerateMax = 100;
  static const int aqiUnhealthySensitiveMax = 150;
  static const int aqiUnhealthyMax = 200;
  static const int aqiVeryUnhealthyMax = 300;

  // ── Disease Labels ────────────────────────────────────────────────────────
  static const List<String> diseaseLabels = [
    'Acne',
    'Eczema',
    'Psoriasis',
    'Contact Dermatitis',
    'Ringworm',
    'Melanoma Screening',
    'Rosacea',
    'Vitiligo',
    'Fungal Infection',
    'Healthy Skin',
  ];

  static const List<String> diseaseKeys = [
    'acne',
    'eczema',
    'psoriasis',
    'dermatitis',
    'ringworm',
    'melanoma',
    'rosacea',
    'vitiligo',
    'fungal_infection',
    'healthy',
  ];

  // ── Skin Types ────────────────────────────────────────────────────────────
  static const List<String> skinTypes = [
    'Normal',
    'Dry',
    'Oily',
    'Combination',
    'Sensitive',
  ];

  // ── Severity Levels ───────────────────────────────────────────────────────
  static const List<String> severityLevels = [
    'Mild',
    'Moderate',
    'Severe',
    'Critical',
  ];

  // ── Genders ───────────────────────────────────────────────────────────────
  static const List<String> genders = ['Male', 'Female', 'Other', 'Prefer not to say'];

  // ── Languages ─────────────────────────────────────────────────────────────
  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिंदी'},
    {'code': 'es', 'name': 'Spanish', 'native': 'Español'},
    {'code': 'fr', 'name': 'French', 'native': 'Français'},
    {'code': 'ar', 'name': 'Arabic', 'native': 'العربية'},
    {'code': 'zh', 'name': 'Chinese', 'native': '中文'},
    {'code': 'pt', 'name': 'Portuguese', 'native': 'Português'},
    {'code': 'de', 'name': 'German', 'native': 'Deutsch'},
  ];

  // ── Pagination ────────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int maxDoctorsShown = 50;
  static const int maxReportsShown = 100;

  // ── Map ───────────────────────────────────────────────────────────────────
  static const double defaultMapZoom = 14.0;
  static const double nearbySearchRadius = 5000.0; // meters
  static const String dermatologistPlaceType = 'doctor';
  static const String hospitalPlaceType = 'hospital';

  // ── Cache ─────────────────────────────────────────────────────────────────
  static const Duration weatherCacheDuration = Duration(minutes: 30);
  static const Duration environmentCacheDuration = Duration(hours: 1);
  static const Duration doctorsCacheDuration = Duration(hours: 6);

  // ── Image ─────────────────────────────────────────────────────────────────
  static const int maxImageSizeMb = 10;
  static const int imageQuality = 85;
  static const double imageTargetWidth = 224;
  static const double imageTargetHeight = 224;

  // ── Notification Channels ─────────────────────────────────────────────────
  static const String uvAlertChannelId = 'uv_alert';
  static const String aqiAlertChannelId = 'aqi_alert';
  static const String medicationChannelId = 'medication';
  static const String skinCareChannelId = 'skin_care';
  static const String appointmentChannelId = 'appointment';
  static const String weatherWarningChannelId = 'weather_warning';

  // ── Emergency ─────────────────────────────────────────────────────────────
  static const String emergencyNumber = '911';
  static const String healthHelplineIndia = '104';
  static const String skinSpecialistHotline = '1-800-DERM-123';
}
