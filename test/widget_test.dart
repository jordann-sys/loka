import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loka/app/app.dart';
import 'package:loka/features/authentication/presentation/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Demo user explores Map, Friends, Chat Room, Safety SOS, and Profile',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const LokaApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Should land on LoginScreen when no session exists.
      expect(find.text('Welcome back'), findsOneWidget);

      // Tap "Preview Demo UI" to enter the full interactive UI showcase.
      await tester.ensureVisible(find.text('Preview Demo UI'));
      await tester.tap(find.text('Preview Demo UI'));
      await tester.pumpAndSettle();

      // Home / Map screen should show demo friends and filters.
      expect(find.text('Alya Pratama'), findsOneWidget);
      expect(find.text('3 friends on map'), findsOneWidget);
      expect(find.text('Nadia Kusuma'), findsOneWidget);

      // Navigate to Friends tab and verify tabs.
      await tester.tap(find.text('Friends'));
      await tester.pumpAndSettle();
      expect(find.text('Friends & Circles'), findsOneWidget);
      expect(find.text('Friends (3)'), findsOneWidget);
      expect(find.text('Requests (2)'), findsOneWidget);

      // Accept a friend request on Requests tab.
      await tester.tap(find.text('Requests (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Bima Wijaya'), findsOneWidget);
      await tester.tap(find.text('Accept').first);
      await tester.pumpAndSettle();
      expect(find.text('Friends (4)'), findsOneWidget);

      // Navigate to Chat tab, open a conversation, and send a message.
      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nadia Kusuma'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'See you soon!');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(find.text('See you soon!'), findsOneWidget);

      // Go back from ChatRoomScreen to Chat tab.
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Navigate to Safety tab.
      await tester.tap(find.text('Safety'));
      await tester.pumpAndSettle();
      expect(find.text('Emergency SOS'), findsOneWidget);
      expect(find.text('HOLD FOR SOS'), findsOneWidget);

      // Navigate to Profile tab and open Saved Places.
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('@alya_pratama'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Saved Places & Geofencing'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Saved Places & Geofencing'));
      await tester.pumpAndSettle();
      expect(find.text('Places & Geofencing'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    },
  );
}
