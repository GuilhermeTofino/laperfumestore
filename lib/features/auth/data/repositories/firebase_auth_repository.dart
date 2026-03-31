import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:la_perfume_store/features/auth/domain/entities/app_user.dart';
import 'package:la_perfume_store/features/auth/domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth =
      firebase_auth.FirebaseAuth.instance;

  AppUser? _mapFirebaseUser(firebase_auth.User? user) {
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  @override
  Stream<AppUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(_mapFirebaseUser);

  @override
  AppUser? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

  @override
  Future<AppUser?> signInWithGoogle() async {
    // google_sign_in v7 uses singleton + authenticate()
    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize();

    final GoogleSignInAccount account = await googleSignIn.authenticate();
    final idToken = account.authentication.idToken;

    final firebase_auth.AuthCredential credential =
        firebase_auth.GoogleAuthProvider.credential(idToken: idToken);

    final firebase_auth.UserCredential userCredential =
        await _firebaseAuth.signInWithCredential(credential);
    return _mapFirebaseUser(userCredential.user);
  }

  @override
  Future<AppUser?> signInWithApple() async {
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    final firebase_auth.OAuthProvider oAuthProvider =
        firebase_auth.OAuthProvider('apple.com');
    final credential = oAuthProvider.credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
    );

    final firebase_auth.UserCredential userCredential =
        await _firebaseAuth.signInWithCredential(credential);
    return _mapFirebaseUser(userCredential.user);
  }

  @override
  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _firebaseAuth.signOut();
  }
}
