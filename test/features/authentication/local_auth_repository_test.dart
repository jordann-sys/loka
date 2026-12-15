import 'package:flutter_test/flutter_test.dart';
import 'package:loka/core/errors/app_exception.dart';
import 'package:loka/features/authentication/data/local_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocalAuthRepository', () {
    late LocalAuthRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repository = LocalAuthRepository(prefs);
    });

    test('registers user, restores session, and signs out', () async {
      final created = await repository.register(
        email: 'alya@loka.app',
        password: 'Password1',
        displayName: 'Alya Pratama',
        username: 'alya_p',
      );

      expect(created.email, 'alya@loka.app');
      expect(created.username, 'alya_p');
      expect(created.lokaId, startsWith('LOKA-'));

      final restored = await repository.restoreSession();
      expect(restored?.uid, created.uid);

      await repository.signOut();
      expect(await repository.restoreSession(), isNull);
    });

    test('rejects duplicate email or username and wrong password', () async {
      await repository.register(
        email: 'alya@loka.app',
        password: 'Password1',
        displayName: 'Alya Pratama',
        username: 'alya_p',
      );

      await expectLater(
        repository.register(
          email: 'alya@loka.app',
          password: 'Password1',
          displayName: 'Another User',
          username: 'other_user',
        ),
        throwsA(isA<AppException>()),
      );

      await expectLater(
        repository.register(
          email: 'other@loka.app',
          password: 'Password1',
          displayName: 'Another User',
          username: 'alya_p',
        ),
        throwsA(isA<AppException>()),
      );

      await repository.signOut();

      await expectLater(
        repository.signIn(email: 'alya@loka.app', password: 'WrongPassword1'),
        throwsA(isA<AppException>()),
      );

      final signedIn = await repository.signIn(
        email: 'alya@loka.app',
        password: 'Password1',
      );
      expect(signedIn.username, 'alya_p');
    });

    test('updates profile preferences and persists them', () async {
      final created = await repository.register(
        email: 'alya@loka.app',
        password: 'Password1',
        displayName: 'Alya Pratama',
        username: 'alya_p',
      );

      final updated = await repository.updateProfile(
        created.copyWith(ghostMode: true, sharingEnabled: false),
      );

      expect(updated.ghostMode, isTrue);
      expect(updated.sharingEnabled, isFalse);

      final restored = await repository.restoreSession();
      expect(restored?.ghostMode, isTrue);
      expect(restored?.sharingEnabled, isFalse);
    });
  });
}
