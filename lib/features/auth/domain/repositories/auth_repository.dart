import '../entities/app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> get authStateChanges;
  Future<AppUser?> signInWithGoogle();
  Future<AppUser?> signInWithApple();
  Future<AppUser?> signInWithEmail(String email, String password);
  Future<void> signOut();
  AppUser? get currentUser;
}
