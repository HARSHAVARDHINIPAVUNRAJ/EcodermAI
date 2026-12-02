import 'dart:math';
import '../../../core/constants/app_constants.dart';

class ChatbotService {
  final _random = Random();

  /// In production: POST to ${AppConstants.backendBaseUrl}/api/v1/chat
  Future<String> sendMessage(String message) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 800 + _random.nextInt(1200)));

    final lower = message.toLowerCase();

    // Keyword-based local responses (fallback until backend is connected)
    if (lower.contains('acne')) {
      return 'Acne vulgaris is caused by clogged hair follicles with oil and dead skin cells. '
          'It commonly occurs during hormonal changes. Treatment includes benzoyl peroxide, '
          'salicylic acid cleansers, and retinoids. Always consult a dermatologist for severe cases.';
    }
    if (lower.contains('eczema') || lower.contains('atopic')) {
      return 'Eczema (atopic dermatitis) causes inflamed, itchy skin. Triggers include '
          'dry weather, soaps, stress, and allergens. Management includes moisturizing '
          'regularly, using mild cleansers, and avoiding triggers. Topical corticosteroids '
          'are used for flare-ups. See a dermatologist for personalized treatment.';
    }
    if (lower.contains('psoriasis')) {
      return 'Psoriasis is a chronic autoimmune condition causing skin cells to multiply '
          'rapidly, creating scaly patches. It\'s not contagious. Treatment includes '
          'topical steroids, vitamin D analogs, light therapy, and biologics for severe cases.';
    }
    if (lower.contains('sunscreen') || lower.contains('spf')) {
      return 'Use a broad-spectrum sunscreen with SPF 30+ daily, even on cloudy days. '
          'For outdoor activities, use SPF 50+ and reapply every 2 hours. '
          'For sensitive skin, mineral sunscreens with zinc oxide or titanium dioxide '
          'are gentler alternatives.';
    }
    if (lower.contains('dry skin') || lower.contains('moistur')) {
      return 'For dry skin: use a gentle, fragrance-free cleanser, apply moisturizer '
          'immediately after bathing while skin is still slightly damp, drink at least '
          '2L of water daily, and use a humidifier indoors. Avoid hot showers which '
          'strip natural oils.';
    }
    if (lower.contains('rash') || lower.contains('rashes')) {
      return 'Skin rashes have many causes: allergic reactions, contact dermatitis, '
          'infections, heat rash, or autoimmune conditions. If a rash is spreading, '
          'painful, or accompanied by fever, seek medical attention promptly. '
          'Avoid scratching, which can worsen irritation.';
    }
    if (lower.contains('dermatologist') || lower.contains('doctor')) {
      return 'You should see a dermatologist if: your skin condition doesn\'t improve '
          'with over-the-counter treatments, you have suspicious moles or spots, '
          'you experience severe or spreading rashes, or you have chronic skin conditions '
          'like psoriasis or eczema. EcoDerm AI can help you find nearby dermatologists!';
    }
    if (lower.contains('melanoma') || lower.contains('mole') || lower.contains('cancer')) {
      return '⚠️ Melanoma warning signs (ABCDE rule): Asymmetry, Border irregularity, '
          'Color variation, Diameter >6mm, Evolving appearance. '
          'If you notice any of these, consult a dermatologist IMMEDIATELY. '
          'Early detection is critical for melanoma survival rates.';
    }
    if (lower.contains('uv') || lower.contains('sun damage')) {
      return 'UV radiation damages DNA in skin cells, causing premature aging and '
          'increasing skin cancer risk. Protect yourself with SPF 50+, protective '
          'clothing, seek shade between 10AM–4PM, and wear UV-blocking sunglasses.';
    }
    if (lower.contains('pollution') || lower.contains('aqi')) {
      return 'Air pollution accelerates skin aging, causes dryness, and worsens '
          'conditions like eczema and rosacea. On high-AQI days: cleanse skin '
          'thoroughly when home, use antioxidant vitamin C serum, and apply a '
          'barrier cream before going out.';
    }
    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return 'Hello! 👋 I\'m EcoDerm AI, your personal skin health assistant. '
          'I can help you understand skin conditions, recommend skincare routines, '
          'explain your scan results, and advise when to see a doctor. '
          'What skin concern can I help you with today?';
    }
    if (lower.contains('thank')) {
      return 'You\'re welcome! 😊 Remember, I\'m always here to help with '
          'your skin health questions. If you have any concerns, '
          'don\'t hesitate to ask or use the Scan feature for an AI analysis.';
    }

    // Generic healthcare response
    return 'That\'s a great question about skin health. Based on current dermatological '
        'research, I recommend consulting with a qualified dermatologist for personalized '
        'advice. In the meantime, maintaining a consistent skincare routine, staying '
        'hydrated, and protecting your skin from UV and pollution are key fundamentals. '
        'Would you like to know more about any specific skin condition?';
  }
}
