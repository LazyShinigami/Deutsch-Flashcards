import 'package:firebase_auth/firebase_auth.dart';

class AuthHandler {
  final _auth = FirebaseAuth.instance;

  Stream<User?> get userStream {
    var result = _auth.authStateChanges();
    print('RESULT IN FIREBASE FUNC: ${result.first}');
    return result;
  }

  signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  signinwithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  signOut() async {
    await _auth.signOut();
  }
}
