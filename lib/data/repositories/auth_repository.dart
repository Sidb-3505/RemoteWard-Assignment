import 'package:firebase_auth/firebase_auth.dart';
import 'package:user_feedback_app/data/database/database_service.dart';
import 'package:user_feedback_app/data/models/app_user.dart';
import 'package:user_feedback_app/data/services/auth_service.dart';

class AuthRepository {
  AuthRepository(this._authService, this._db);

  final AuthService _authService;
  final DatabaseService _db;

  /// Emits the signed-in owner (persisting it locally) or null when signed out.
  Stream<AppUser?> get userStream => _authService.userChanges.asyncMap((user) async {
        if (user == null) return null;
        final owner = _map(user);
        await _db.upsertOwner(owner);
        return owner;
      });

  AppUser? get currentUser {
    final user = _authService.currentUser;
    return user == null ? null : _map(user);
  }

  Future<void> signInWithGoogle() => _authService.signInWithGoogle();
  Future<void> signOut() => _authService.signOut();

  AppUser _map(User user) {
    final email = user.email ?? '';
    return AppUser(
      uid: user.uid,
      name: user.displayName ?? (email.contains('@') ? email.split('@').first : 'Owner'),
      email: email,
      photoUrl: user.photoURL,
    );
  }
}
