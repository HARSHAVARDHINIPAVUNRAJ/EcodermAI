// Firebase service — stubbed for demo mode.
// Replace with real Firebase implementation after adding
// google-services.json (Android) and GoogleService-Info.plist (iOS).

class FirebaseService {
  // ── Auth stubs ─────────────────────────────────────────────────────────────
  static String? get currentUid => 'demo_user_123';
  static String? get currentUserEmail => 'demo@ecoderm.ai';
  static String? get currentUserName => 'Alex Johnson';

  static Future<Map<String, dynamic>> signInWithEmail(
      String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return {'uid': 'demo_user_123', 'email': email};
  }

  static Future<Map<String, dynamic>> registerWithEmail(
      String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return {'uid': 'demo_user_123', 'email': email};
  }

  static Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 600));
  }

  // ── Firestore stubs ────────────────────────────────────────────────────────
  static Future<void> saveUserProfile(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  static Future<Map<String, dynamic>?> getUserProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return {
      'uid': 'demo_user_123',
      'name': 'Alex Johnson',
      'email': 'demo@ecoderm.ai',
      'skinType': 'Normal',
      'age': 28,
      'gender': 'Male',
      'height': 175.0,
      'weight': 72.0,
      'outdoorHours': 3.5,
      'waterIntake': 2.0,
      'lifestyle': 'Moderately Active',
    };
  }

  static Future<void> savePrediction(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  static Future<void> saveChatMessage({
    required String userMessage,
    required String botResponse,
    required String sessionId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  static Future<String> uploadSkinImage(dynamic imageFile) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return 'https://via.placeholder.com/224x224.png?text=Skin+Image';
  }

  static Future<String> uploadProfileImage(dynamic imageFile) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return 'https://via.placeholder.com/100x100.png?text=Avatar';
  }

  static Future<void> saveFavoriteDoctor(String doctorId) async {}
  static Future<void> removeFavoriteDoctor(String doctorId) async {}
  static Future<void> deleteUserAccount() async {}
}
