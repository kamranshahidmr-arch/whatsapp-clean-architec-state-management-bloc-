import 'package:firebase_auth/firebase_auth.dart';
import 'package:whatsapp_bloc/infrastructure/models/user_model/user_model.dart';

abstract class UserRepository {
  Future<void> createUser(UserModel userModel);

  Stream<UserModel> getUser(String uid);

  Future<void> updateUser(UserModel userModel);

  Stream<List<UserModel>> getAllUsersExceptCurrent(String currentUserId);
  Stream<List<UserModel>> getAllUsers();

}
