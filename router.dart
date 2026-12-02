import 'package:flutter/material.dart';
import '../core/constants/app_routes.dart';

// Auth
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/onboarding_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/otp_screen.dart';

// Profile
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/profile_setup_screen.dart';

// Main shell
import '../app/main_shell.dart';

// Dashboard
import '../features/dashboard/screens/dashboard_screen.dart';

// Skin Analysis
import '../features/skin_analysis/screens/skin_analysis_screen.dart';
import '../features/skin_analysis/screens/prediction_result_screen.dart';

// Environment
import '../features/environment/screens/environment_screen.dart';

// Risk Assessment
import '../features/risk_assessment/screens/risk_assessment_screen.dart';

// Doctors
import '../features/doctors/screens/nearby_doctors_screen.dart';
import '../features/doctors/screens/doctor_detail_screen.dart';

// Chatbot
import '../features/chatbot/screens/chatbot_screen.dart';

// Reports
import '../features/reports/screens/reports_screen.dart';
import '../features/reports/screens/report_detail_screen.dart';

// Settings
import '../features/settings/screens/settings_screen.dart';

// Emergency
import '../features/emergency/screens/emergency_screen.dart';

class AppRouter {
  static final GlobalKey<ScaffoldMessengerState> scaffoldKey =
      GlobalKey<ScaffoldMessengerState>();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ── Auth ──────────────────────────────────────────────────────────────
      case AppRoutes.splash:
        return _fadeRoute(const SplashScreen(), settings);

      case AppRoutes.onboarding:
        return _slideRoute(const OnboardingScreen(), settings);

      case AppRoutes.login:
        return _fadeRoute(const LoginScreen(), settings);

      case AppRoutes.register:
        return _slideRoute(const RegisterScreen(), settings);

      case AppRoutes.forgotPassword:
        return _slideRoute(const ForgotPasswordScreen(), settings);

      case AppRoutes.otpVerification:
        final email = settings.arguments as String? ?? '';
        return _slideRoute(OtpScreen(email: email), settings);

      // ── Profile ───────────────────────────────────────────────────────────
      case AppRoutes.profileSetup:
        return _slideRoute(const ProfileSetupScreen(), settings);

      case AppRoutes.profile:
        return _slideRoute(const ProfileScreen(), settings);

      case AppRoutes.editProfile:
        return _slideRoute(const ProfileSetupScreen(), settings);

      // ── Main Shell (bottom nav) ───────────────────────────────────────────
      case AppRoutes.main:
        return _fadeRoute(const MainShell(), settings);

      case AppRoutes.dashboard:
        return _fadeRoute(const DashboardScreen(), settings);

      // ── Skin Analysis ──────────────────────────────────────────────────────
      case AppRoutes.skinAnalysis:
        return _slideRoute(const SkinAnalysisScreen(), settings);

      case AppRoutes.predictionResult:
        return _slideRoute(const PredictionResultScreen(), settings);

      // ── Environment ────────────────────────────────────────────────────────
      case AppRoutes.environment:
        return _slideRoute(const EnvironmentScreen(), settings);

      // ── Risk Assessment ────────────────────────────────────────────────────
      case AppRoutes.riskAssessment:
        return _slideRoute(const RiskAssessmentScreen(), settings);

      // ── Doctors ────────────────────────────────────────────────────────────
      case AppRoutes.nearbyDoctors:
        return _slideRoute(const NearbyDoctorsScreen(), settings);

      case AppRoutes.doctorDetail:
        return _slideRoute(const DoctorDetailScreen(), settings);

      // ── Chatbot ────────────────────────────────────────────────────────────
      case AppRoutes.chatbot:
        return _slideRoute(const ChatbotScreen(), settings);

      // ── Reports ────────────────────────────────────────────────────────────
      case AppRoutes.reports:
        return _slideRoute(const ReportsScreen(), settings);

      case AppRoutes.reportDetail:
        return _slideRoute(const ReportDetailScreen(), settings);

      // ── Settings ───────────────────────────────────────────────────────────
      case AppRoutes.settings:
        return _slideRoute(const SettingsScreen(), settings);

      // ── Emergency ──────────────────────────────────────────────────────────
      case AppRoutes.emergency:
        return _slideRoute(const EmergencyScreen(), settings);

      default:
        return _errorRoute(settings.name ?? 'Unknown');
    }
  }

  // ── Transition helpers ────────────────────────────────────────────────────
  static PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static PageRouteBuilder _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  static Route<dynamic> _errorRoute(String routeName) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(child: Text('No route defined for: $routeName')),
      ),
    );
  }
}
