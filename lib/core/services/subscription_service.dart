import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionService {
  SubscriptionService._();

  static final SubscriptionService instance = SubscriptionService._();
  static const String _premiumKey = 'skinly_is_premium_active';
  static const String _methodKey = 'skinly_last_payment_method';

  Future<bool> isPremiumActive() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_premiumKey) ?? false;
  }

  Future<String> lastPaymentMethod() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_methodKey) ?? '';
  }

  Future<void> activatePremium({required String paymentMethod}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, true);
    await prefs.setString(_methodKey, paymentMethod);
  }

  Future<void> resetPremium() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_premiumKey);
    await prefs.remove(_methodKey);
  }
}
