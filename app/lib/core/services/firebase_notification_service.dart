import 'package:firebase_messaging/firebase_messaging.dart';
import 'notification_service.dart';

class FirebaseNotificationService implements NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  @override
  Future<void> requestPermissions() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  @override
  Future<String?> getFcmToken() async {
    return await _messaging.getToken();
  }

  void setupForegroundListener(Function(RemoteMessage) onMessage) {
    FirebaseMessaging.onMessage.listen(onMessage);
  }
}
