import 'package:firebase_auth/firebase_auth.dart';

import '../../repo/auth_repo/auth_repository.dart';

class AuthServices extends AuthRepository {
  @override
  Future<UserCredential> createUser(String email, String password) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserCredential> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future logOut() async {
    await FirebaseAuth.instance.signOut();
  }
}
