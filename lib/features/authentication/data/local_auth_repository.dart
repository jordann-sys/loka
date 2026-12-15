import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../shared/models/user_profile.dart';
import '../domain/auth_repository.dart';

/// Phase 1 local persistence adapter for authentication flows.
///
/// Stores registered accounts and the active session in [SharedPreferences]
/// until Firebase Auth & Firestore are connected in Phase 2.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _accountsKey = 'loka_phase1_accounts_v1';
  static const _activeUidKey = 'loka_phase1_active_uid_v1';
  static const _uuid = Uuid();

  @override
  Future<UserProfile?> restoreSession() async {
    final activeUid = _prefs.getString(_activeUidKey);
    if (activeUid == null || activeUid.isEmpty) {
      return null;
    }
    final accounts = _readAccounts();
    for (final record in accounts) {
      if (record.profile.uid == activeUid) {
        return record.profile;
      }
    }
    await _prefs.remove(_activeUidKey);
    return null;
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _readAccounts();

    for (final record in accounts) {
      if (record.profile.email.toLowerCase() == normalizedEmail) {
        if (record.passwordDigest != _hashPassword(password, record.profile.uid)) {
          throw const AppException(
            'Incorrect email or password.',
            code: 'invalid-credentials',
          );
        }
        await _prefs.setString(_activeUidKey, record.profile.uid);
        return record.profile;
      }
    }

    throw const AppException(
      'No local account matches that email. Create an account first.',
      code: 'user-not-found',
    );
  }

  @override
  Future<UserProfile> register({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedUsername = username.trim().toLowerCase();
    final accounts = _readAccounts();

    if (accounts.any((a) => a.profile.email.toLowerCase() == normalizedEmail)) {
      throw const AppException(
        'An account with this email already exists.',
        code: 'email-already-in-use',
      );
    }

    if (accounts.any((a) => a.profile.username == normalizedUsername)) {
      throw const AppException(
        'That username is already taken.',
        code: 'username-already-in-use',
      );
    }

    final uid = _uuid.v4();
    final shortCode = uid.replaceAll('-', '').substring(0, 6).toUpperCase();
    final profile = UserProfile(
      uid: uid,
      lokaId: 'LOKA-$shortCode',
      email: normalizedEmail,
      username: normalizedUsername,
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
    );

    final updatedAccounts = [
      ...accounts,
      _StoredAccount(
        profile: profile,
        passwordDigest: _hashPassword(password, uid),
      ),
    ];

    await _writeAccounts(updatedAccounts);
    await _prefs.setString(_activeUidKey, uid);
    return profile;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _readAccounts();
    final exists = accounts.any(
      (a) => a.profile.email.toLowerCase() == normalizedEmail,
    );

    if (!exists) {
      throw const AppException(
        'No account is registered with this email address.',
        code: 'user-not-found',
      );
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final accounts = _readAccounts();
    final index = accounts.indexWhere((a) => a.profile.uid == profile.uid);
    if (index == -1) {
      throw const AppException(
        'Active account could not be found.',
        code: 'user-not-found',
      );
    }

    accounts[index] = _StoredAccount(
      profile: profile,
      passwordDigest: accounts[index].passwordDigest,
    );
    await _writeAccounts(accounts);
    return profile;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_activeUidKey);
  }

  List<_StoredAccount> _readAccounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => _StoredAccount.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _writeAccounts(List<_StoredAccount> accounts) async {
    final encoded = jsonEncode(accounts.map((a) => a.toJson()).toList());
    await _prefs.setString(_accountsKey, encoded);
  }

  String _hashPassword(String password, String salt) {
    // Simple local digest for Phase 1 stub; Phase 2 delegates auth to Firebase Auth.
    final bytes = utf8.encode('$salt::$password');
    var hash = 0x811c9dc5;
    for (final byte in bytes) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}

class _StoredAccount {
  const _StoredAccount({
    required this.profile,
    required this.passwordDigest,
  });

  final UserProfile profile;
  final String passwordDigest;

  Map<String, dynamic> toJson() {
    return {
      'profile': profile.toJson(),
      'passwordDigest': passwordDigest,
    };
  }

  factory _StoredAccount.fromJson(Map<String, dynamic> json) {
    return _StoredAccount(
      profile: UserProfile.fromJson(json['profile'] as Map<String, dynamic>),
      passwordDigest: json['passwordDigest'] as String,
    );
  }
}
