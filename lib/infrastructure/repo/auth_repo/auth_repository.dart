import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Future<UserCredential> createUser(String email, String password);
  Future<UserCredential> signIn(String email, String password);
  Future logOut();
}