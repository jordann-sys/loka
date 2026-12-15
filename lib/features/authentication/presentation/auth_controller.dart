import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/errors/app_exception.dart';
import '../../../shared/models/user_profile.dart';
import '../data/local_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_state.dart';

/// Must be overridden in [ProviderScope] during app startup with initialized prefs.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden before running the app.',
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalAuthRepository(prefs);
});

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Listenable bridge so GoRouter reacts cleanly to auth state transitions.
class AuthRouterNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final authRouterNotifierProvider = Provider<AuthRouterNotifier>((ref) {
  final notifier = AuthRouterNotifier();
  ref.listen<AuthState>(authControllerProvider, (_, _) {
    notifier.notify();
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});

class AuthController extends Notifier<AuthState> {
  late final AuthRepository _repository;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    Future.microtask(_restore);
    return const AuthState.initializing();
  }

  Future<void> _restore() async {
    try {
      final profile = await _repository.restoreSession();
      if (profile == null) {
        state = const AuthState.unauthenticated();
      } else {
        state = AuthState.authenticated(profile);
      }
    } catch (error) {
      state = AuthState.unauthenticated(
        errorMessage: error.toString(),
      );
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      final profile = await _repository.signIn(
        email: email,
        password: password,
      );
      state = AuthState.authenticated(profile);
      return true;
    } on AppException catch (e) {
      state = AuthState.unauthenticated(errorMessage: e.message);
      return false;
    } catch (_) {
      state = const AuthState.unauthenticated(
        errorMessage: 'Unable to sign in right now. Please try again.',
      );
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      final profile = await _repository.register(
        email: email,
        password: password,
        displayName: displayName,
        username: username,
      );
      state = AuthState.authenticated(profile);
      return true;
    } on AppException catch (e) {
      state = AuthState.unauthenticated(errorMessage: e.message);
      return false;
    } catch (_) {
      state = const AuthState.unauthenticated(
        errorMessage: 'Unable to create your account. Please try again.',
      );
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      await _repository.sendPasswordReset(email);
      state = const AuthState.unauthenticated(
        infoMessage:
            'Local verification succeeded. Email reset links will be sent via Firebase Auth once Phase 2 is configured.',
      );
      return true;
    } on AppException catch (e) {
      state = AuthState.unauthenticated(errorMessage: e.message);
      return false;
    } catch (_) {
      state = const AuthState.unauthenticated(
        errorMessage: 'Unable to process password reset.',
      );
      return false;
    }
  }

  Future<void> updateProfile(UserProfile updated) async {
    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    try {
      final saved = await _repository.updateProfile(updated);
      state = AuthState.authenticated(saved);
    } on AppException catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Unable to save profile updates.',
      );
    }
  }

  Future<void> toggleLocationSharing(bool enabled) async {
    final current = state.user;
    if (current == null) return;
    await updateProfile(current.copyWith(sharingEnabled: enabled));
  }

  Future<void> toggleGhostMode(bool enabled) async {
    final current = state.user;
    if (current == null) return;
    await updateProfile(current.copyWith(ghostMode: enabled));
  }

  Future<void> signOut() async {
    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    await _repository.signOut();
    state = const AuthState.unauthenticated();
  }

  /// Instant UI preview sign-in for reviewing screens without manual form entry.
  Future<void> signInDemo() async {
    state = state.copyWith(isSubmitting: true, clearError: true, clearInfo: true);
    const demoEmail = 'alya.demo@loka.app';
    const demoPass = 'LokaDemo1';
    try {
      final profile = await _repository.signIn(
        email: demoEmail,
        password: demoPass,
      );
      state = AuthState.authenticated(profile);
    } on AppException {
      final created = await _repository.register(
        email: demoEmail,
        password: demoPass,
        displayName: 'Alya Pratama',
        username: 'alya_pratama',
      );
      state = AuthState.authenticated(created);
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }
}
