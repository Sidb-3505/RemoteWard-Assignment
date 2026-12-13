import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
      : _auth = auth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  Stream<User?> get userChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User> signInWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) throw const SignInCancelledException();

      final googleAuth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user == null) throw const AppException('Could not read your Google account.');
      return user;
    } on AppException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Authentication failed. Please try again.');
    } catch (_) {
      throw const AppException('Google sign-in failed. Check your connection and try again.');
    }
  }

  Future<void> signOut() async {
    await Future.wait([_googleSignIn.signOut(), _auth.signOut()]);
  }
}
