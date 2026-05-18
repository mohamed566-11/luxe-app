import 'package:firebase_analytics/firebase_analytics.dart';
import 'analytics_service.dart';

class FirebaseAnalyticsService implements AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  @override
  Future<void> logEvent(String name, Map<String, Object?> parameters) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  Future<void> logAddToCart(String itemId, int quantity) async {
    await _analytics.logEvent(name: 'add_to_cart', parameters: {'item_id': itemId, 'quantity': quantity});
  }

  Future<void> logRemoveFromCart(String itemId) async {
    await _analytics.logEvent(name: 'remove_from_cart', parameters: {'item_id': itemId});
  }
}
