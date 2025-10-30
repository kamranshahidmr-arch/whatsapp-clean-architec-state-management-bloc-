import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:whatsapp_bloc/infrastructure/models/user_model/user_model.dart';
import 'package:whatsapp_bloc/infrastructure/repo/user_repo/user_repository.dart';

import '../../../app_const/app_strings.dart';
import '../../../utils/Utils/utils.dart';

class UserServices extends UserRepository {
  @override
  Future<void> createUser(UserModel userModel) async {
    return await FirebaseFirestore.instance
        .collection(AppStrings.userCollection)
        .doc(userModel.uId.toString())
        .set(userModel.toJson(uId: userModel.uId.toString()));
  }

  @override
  Stream<UserModel> getUser(String uid) {
    return FirebaseFirestore.instance
        .collection(AppStrings.userCollection)
        .doc(uid)
        .snapshots()
        .map((event) {
          return UserModel.fromJson(event.data() as Map<String, dynamic>);
        });
  }

  @override
  Future<void> updateUser(UserModel userModel) async {
    return await FirebaseFirestore.instance
        .collection(AppStrings.userCollection)
        .doc(userModel.uId.toString())
        .set(userModel.toJson(uId: userModel.uId.toString()));
  }

  @override
  Stream<List<UserModel>> getAllUsersExceptCurrent(currentUserId) {
    return FirebaseFirestore.instance
        .collection(AppStrings.userCollection)
        .where("uId", isNotEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return UserModel.fromJson(doc.data() as Map<String, dynamic>);
          }).toList();
        });
  }

  @override
  Stream<List<UserModel>> getAllUsers() {
    return FirebaseFirestore.instance
        .collection(AppStrings.userCollection)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return UserModel.fromJson(doc.data() as Map<String, dynamic>);
          }).toList();
        });
  }
  Stream<bool> getUserStatus(String userId) {
    return FirebaseFirestore.instance
        .collection(AppStrings.userCollection)
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.data();
      if (data == null || data['isOnline'] == null) {
        return false;
      }
      return data['isOnline'] as bool;
    });
  }

}
