class AppRoutes {
  AppRoutes._();

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';

  // ── Main ──────────────────────────────────────────────────────────────────
  static const String main = '/main';
  static const String dashboard = '/dashboard';

  // ── Profile ───────────────────────────────────────────────────────────────
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String profileSetup = '/profile/setup';

  // ── Skin Analysis ─────────────────────────────────────────────────────────
  static const String skinAnalysis = '/skin-analysis';
  static const String predictionResult = '/skin-analysis/result';
  static const String diseaseDetail = '/skin-analysis/disease';

  // ── Environment ───────────────────────────────────────────────────────────
  static const String environment = '/environment';
  static const String environmentDetail = '/environment/detail';

  // ── Risk Assessment ───────────────────────────────────────────────────────
  static const String riskAssessment = '/risk-assessment';
  static const String recommendations = '/recommendations';

  // ── Doctors ───────────────────────────────────────────────────────────────
  static const String nearbyDoctors = '/nearby-doctors';
  static const String doctorDetail = '/nearby-doctors/detail';
  static const String doctorMap = '/nearby-doctors/map';

  // ── Chatbot ───────────────────────────────────────────────────────────────
  static const String chatbot = '/chatbot';

  // ── Reports ───────────────────────────────────────────────────────────────
  static const String reports = '/reports';
  static const String reportDetail = '/reports/detail';
  static const String reportPdf = '/reports/pdf';

  // ── Settings ──────────────────────────────────────────────────────────────
  static const String settings = '/settings';
  static const String notificationSettings = '/settings/notifications';
  static const String privacySettings = '/settings/privacy';
  static const String languageSettings = '/settings/language';

  // ── Emergency ─────────────────────────────────────────────────────────────
  static const String emergency = '/emergency';
  static const String nearbyHospitals = '/emergency/hospitals';
}
