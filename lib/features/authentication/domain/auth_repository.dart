import '../../../shared/models/user_profile.dart';

/// Contract for authentication and user profile persistence.
///
/// Phase 1 uses [LocalAuthRepository] backed by SharedPreferences.
/// Phase 2 swaps in a FirebaseAuth + Cloud Firestore implementation.
abstract interface class AuthRepository {
  Future<UserProfile?> restoreSession();

  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<UserProfile> register({
    required String email,
    required String password,
    required String displayName,
    required String username,
  });

  Future<void> sendPasswordReset(String email);

  Future<UserProfile> updateProfile(UserProfile profile);

  Future<void> signOut();
}
