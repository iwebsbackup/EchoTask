import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'push_service.dart';

const adminNode = 'Admin';
const employeeNode = 'Employees';
const _domain = '@proximatix.com';

/// Accounts created in Firebase on first login.
/// Firebase Auth needs 6+ chars, so employee password is 123456.
const _seed = <String, String>{
  'admin': 'Admin@123',
  'anurag': '123456',
  'abhishek': '123456',
  'ayushi': '123456',
  'sparsh': '123456',
  'arpita': '123456',
  'deepshikha': '123456',
  'manish': '123456',
  'shaurya': '123456',
  'sneha': '123456',
  'vandna': '123456',
  'vikas': '123456',
};

class AuthService {
  AuthService._();

  static List<String> get employeeUsernames =>
      _seed.keys.where((u) => u != 'admin').toList();

  static String get username =>
      FirebaseAuth.instance.currentUser?.email?.split('@').first ?? '';

  static String get displayName => username.isEmpty
      ? 'User'
      : '${username[0].toUpperCase()}${username.substring(1)}';

  /// Accepts username or full email.
  static Future<void> signIn(String input, String password) async {
    var email = input.trim().toLowerCase();
    if (!email.contains('@')) email = '$email$_domain';
    final username = email.split('@').first;
    final auth = FirebaseAuth.instance;

    UserCredential cred;
    try {
      cred = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      final canCreate =
          (e.code == 'user-not-found' || e.code == 'invalid-credential') &&
          email.endsWith(_domain) &&
          _seed[username] == password;
      if (!canCreate) rethrow;
      cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    }

    // Runs every login, so a failed earlier write gets repaired.
    final node = username == 'admin' ? adminNode : employeeNode;
    await FirebaseDatabase.instance.ref('$node/${cred.user!.uid}').update({
      'username': username,
      'email': email,
    });
    await FirebaseDatabase.instance.ref('Directory/${cred.user!.uid}').set({
      'username': username,
      'email': email,
    });
  }

  static Future<void> signOut() async {
    await PushService.removeToken();
    await FirebaseAuth.instance.signOut();
  }
}
