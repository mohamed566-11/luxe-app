abstract class NotificationService {
  Future<void> requestPermissions();
  Future<String?> getFcmToken();
}
