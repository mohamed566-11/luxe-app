abstract class AuthService {
  Future<void> signInWithEmail(String email, String password);
  Future<void> signUpWithEmail(
    String email,
    String password,
    String fullName, {
    String? phone,
  });
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
}
