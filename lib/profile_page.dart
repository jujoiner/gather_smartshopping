import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'AuthCRUD/auth_service.dart';
import 'AuthCRUD/sign_in_page.dart';
import 'AuthCRUD/sign_up_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.authService});

  final AuthService? authService;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final AuthService _authService;
  late Stream<AuthUser?> _authStateChanges;
  bool _isSigningOut = false;
  String? _signOutError;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? FirebaseAuthService();
    _authStateChanges = _authService.authStateChanges;
  }

  Future<void> _openSignIn() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            SignInPage(authService: _authService),
      ),
    );
  }

  Future<void> _openSignUp() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            SignUpPage(authService: _authService),
      ),
    );
  }

  Future<void> _signOut() async {
    setState(() {
      _isSigningOut = true;
      _signOutError = null;
    });

    try {
      await _authService.signOut();
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          _signOutError = authErrorMessage(exception);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return StreamBuilder<AuthUser?>(
      stream: _authStateChanges,
      builder: (BuildContext context, AsyncSnapshot<AuthUser?> snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text('Could not load your sign-in status.'),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _authStateChanges = _authService.authStateChanges;
                      });
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final AuthUser? user = snapshot.data;
        if (user == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Icon(Icons.account_circle_outlined, size: 72),
                    const SizedBox(height: 16),
                    Text(
                      'Your profile',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sign in or create an account to get started.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const ValueKey<String>('profile-sign-in'),
                      onPressed: _openSignIn,
                      child: const Text('Sign in'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      key: const ValueKey<String>('profile-sign-up'),
                      onPressed: _openSignUp,
                      child: const Text('Create account'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Icon(Icons.account_circle_outlined, size: 72),
                  const SizedBox(height: 16),
                  Text(
                    'Your profile',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(user.email ?? 'Signed in', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    key: const ValueKey<String>('profile-sign-out'),
                    onPressed: _isSigningOut ? null : _signOut,
                    icon: const Icon(Icons.logout),
                    label: _isSigningOut
                        ? const Text('Signing out...')
                        : const Text('Sign out'),
                  ),
                  if (_signOutError != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      _signOutError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
