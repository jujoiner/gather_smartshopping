import 'package:firebase_auth/firebase_auth.dart';

class AuthUser {
  const AuthUser({required this.email, this.uid});

  final String? email;
  final String? uid;
}

abstract interface class AuthService {
  Stream<AuthUser?> get authStateChanges;

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({required String email, required String password});

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(
        (User? user) =>
            user == null ? null : AuthUser(email: user.email, uid: user.uid),
      );

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();
}

String authErrorMessage(FirebaseAuthException exception) {
  return switch (exception.code) {
    'invalid-email' => 'Enter a valid email address.',
    'user-not-found' => 'No account exists for this email.',
    'wrong-password' ||
    'invalid-credential' => 'The email or password is incorrect.',
    'email-already-in-use' => 'An account already exists for this email.',
    'weak-password' => 'Choose a stronger password.',
    'operation-not-allowed' =>
      'Email and password sign-in is not enabled for this Firebase project.',
    'too-many-requests' => 'Too many attempts. Please try again later.',
    _ => exception.message ?? 'Authentication failed. Please try again.',
  };
}
