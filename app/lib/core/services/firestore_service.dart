abstract class FirestoreService {
  Future<Map<String, dynamic>?> getDocument(String path);
  Future<void> setDocument(String path, Map<String, dynamic> data);
}
