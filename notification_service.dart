// Notification service — minimal stub so app runs without plugin setup.
// Replace with full flutter_local_notifications implementation in production.

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  Future<void> initialize() async {
    // No-op in demo mode
  }

  Future<void> showUVAlert(double uvIndex) async {}
  Future<void> showAQIAlert(int aqi) async {}
  Future<void> showSunscreenReminder() async {}
  Future<void> showWaterReminder() async {}
  Future<void> showMedicationReminder(String medication) async {}
  Future<void> showAppointmentReminder(
      String doctorName, DateTime appointmentTime) async {}
  Future<void> scheduleDailySunscreenReminder({
    required int hour,
    required int minute,
  }) async {}
  Future<void> scheduleDailyWaterReminder() async {}
  Future<void> cancelAll() async {}
  Future<void> cancel(int id) async {}
}
