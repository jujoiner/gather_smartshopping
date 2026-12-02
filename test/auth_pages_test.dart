import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather_smartshopping/AuthCRUD/auth_service.dart';
import 'package:gather_smartshopping/AuthCRUD/sign_in_page.dart';
import 'package:gather_smartshopping/AuthCRUD/sign_up_page.dart';
import 'package:gather_smartshopping/main.dart';
import 'package:gather_smartshopping/profile_page.dart';

import 'test_gather_data_store.dart';

class _FakeAuthService implements AuthService {
  _FakeAuthService({AuthUser? initialUser}) : _currentUser = initialUser {
    _stateChanges = StreamController<AuthUser?>.broadcast();
  }

  late final StreamController<AuthUser?> _stateChanges;
  AuthUser? _currentUser;
  String? signedInEmail;
  String? signedUpEmail;

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield _currentUser;
    yield* _stateChanges.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signedInEmail = email;
    _currentUser = AuthUser(email: email, uid: 'test-user');
    _stateChanges.add(_currentUser);
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    signedUpEmail = email;
    _currentUser = AuthUser(email: email, uid: 'test-user');
    _stateChanges.add(_currentUser);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _stateChanges.add(null);
  }

  Future<void> dispose() => _stateChanges.close();
}

void main() {
  testWidgets('Profile offers sign-in and sign-up pages when signed out', (
    WidgetTester tester,
  ) async {
    final _FakeAuthService authService = _FakeAuthService();

    await tester.pumpWidget(
      MainApp(authService: authService, dataStore: TestGatherDataStore()),
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('profile-sign-in')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('profile-sign-up')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('profile-sign-in')));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('profile-sign-up')));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await authService.dispose();
  });

  testWidgets(
    'Other tabs stay locked until sign-in and lock again on sign-out',
    (WidgetTester tester) async {
      final _FakeAuthService authService = _FakeAuthService();

      await tester.pumpWidget(
        MainApp(authService: authService, dataStore: TestGatherDataStore()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your profile'), findsOneWidget);
      expect(find.text('New List'), findsNothing);

      await tester.tap(find.text('Lists'));
      await tester.pumpAndSettle();
      expect(find.text('Your profile'), findsOneWidget);
      expect(find.text('New List'), findsNothing);

      await tester.drag(find.byType(TabBarView), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Your profile'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('profile-sign-in')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('sign-in-email')),
        'user@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sign-in-password')),
        'password123',
      );
      await tester.tap(find.byKey(const ValueKey<String>('submit-sign-in')));
      await tester.pumpAndSettle();
      expect(find.text('user@example.com'), findsOneWidget);

      await tester.tap(find.text('Lists'));
      await tester.pumpAndSettle();
      expect(find.text('New List'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('profile-sign-out')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lists'));
      await tester.pumpAndSettle();
      expect(find.text('Your profile'), findsOneWidget);
      expect(find.text('New List'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await authService.dispose();
    },
  );

  testWidgets('Sign-in submits entered credentials', (
    WidgetTester tester,
  ) async {
    final _FakeAuthService authService = _FakeAuthService();

    await tester.pumpWidget(
      MaterialApp(home: ProfilePage(authService: authService)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('profile-sign-in')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('sign-in-email')),
      '  user@example.com ',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('sign-in-password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey<String>('submit-sign-in')));
    await tester.pumpAndSettle();

    expect(authService.signedInEmail, 'user@example.com');
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await authService.dispose();
  });

  testWidgets(
    'Sign-up requires matching passwords before creating an account',
    (WidgetTester tester) async {
      final _FakeAuthService authService = _FakeAuthService();

      await tester.pumpWidget(
        MaterialApp(home: ProfilePage(authService: authService)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('profile-sign-up')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('sign-up-email')),
        'new@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sign-up-password')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sign-up-confirm-password')),
        'different-password',
      );
      await tester.tap(find.byKey(const ValueKey<String>('submit-sign-up')));
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(authService.signedUpEmail, isNull);

      await tester.enterText(
        find.byKey(const ValueKey<String>('sign-up-confirm-password')),
        'password123',
      );
      await tester.tap(find.byKey(const ValueKey<String>('submit-sign-up')));
      await tester.pumpAndSettle();

      expect(authService.signedUpEmail, 'new@example.com');
      expect(find.byType(ProfilePage), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await authService.dispose();
    },
  );

  testWidgets('Profile signs out and shows the signed-out actions', (
    WidgetTester tester,
  ) async {
    final _FakeAuthService authService = _FakeAuthService(
      initialUser: const AuthUser(email: 'existing@example.com'),
    );

    await tester.pumpWidget(
      MaterialApp(home: ProfilePage(authService: authService)),
    );
    await tester.pumpAndSettle();
    expect(find.text('existing@example.com'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('profile-sign-out')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('profile-sign-in')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('profile-sign-up')),
      findsOneWidget,
    );
    expect(find.text('existing@example.com'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await authService.dispose();
  });
}
