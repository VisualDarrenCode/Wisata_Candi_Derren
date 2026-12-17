import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joy/main.dart';
import 'package:joy/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('registers locally and opens the Candi home screen on sign in', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Belum punya akun? Daftar di sini.'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('signup-name')),
      'Darren Ariyo',
    );
    await tester.enterText(
      find.byKey(const ValueKey('signup-username')),
      'darren',
    );
    await tester.enterText(
      find.byKey(const ValueKey('signup-password')),
      'secret',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('name'), isNot('Darren Ariyo'));
    expect(preferences.getString('username'), isNot('darren'));
    expect(preferences.getString('password'), isNot('secret'));
    expect(preferences.getString('key'), isNotNull);
    expect(preferences.getString('iv'), isNotNull);

    await tester.enterText(
      find.byKey(const ValueKey('signin-username')),
      'darren',
    );
    await tester.enterText(
      find.byKey(const ValueKey('signin-password')),
      'secret',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Wisata Candi'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-action')));
    await tester.pumpAndSettle();
    expect(find.text(': Darren Ariyo'), findsOneWidget);
    expect(find.text(': darren'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('profile-edit-name')),
      'Darren Updated',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text(': Darren Updated'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-sign-out')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('signin-username')),
      'darren',
    );
    await tester.enterText(
      find.byKey(const ValueKey('signin-password')),
      'secret',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-action')));
    await tester.pumpAndSettle();
    expect(find.text(': Darren Updated'), findsOneWidget);
  });
}
