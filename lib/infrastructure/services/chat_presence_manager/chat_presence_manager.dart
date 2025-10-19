import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:whatsapp_bloc/app_const/app_strings.dart';

class ChatPresenceManager {
  static Future<void> setUserActive({
    required String chatId,
    required String currentUserId,
    required String receiverId,
    required bool isActive,
  }) async {
    final docRef = FirebaseFirestore.instance
        .collection(AppStrings.chatCollection)
        .doc(chatId);
    final snapshot = await docRef.get();

    if (snapshot.exists) {
      final data = snapshot.data() ?? {};
      final senderId = data['senderId'];
      final receiverId = data['receiverId'];

      if (senderId != null && receiverId != null) {
        if (senderId == currentUserId) {
          await docRef.set({
            'isSenderActive': isActive,
          }, SetOptions(merge: true));
        } else if (receiverId == currentUserId) {
          await docRef.set({
            'isReceiverActive': isActive,
          }, SetOptions(merge: true));
        }
      } else {
        await _fallbackPresence(docRef, currentUserId, receiverId, isActive);
      }
    } else {
      await docRef.set({
        'chatId': chatId,
        'senderId': currentUserId,
        'receiverId': receiverId,
        'isSenderActive': false,
        'isReceiverActive': false,
      }, SetOptions(merge: true));
    }
  }

  static Future<void> _fallbackPresence(
    DocumentReference docRef,
    String currentUserId,
    String receiverId,
    bool isActive,
  ) async {
    await docRef.set({
      'isSenderActive': currentUserId != receiverId ? isActive : false,
      'isReceiverActive': currentUserId == receiverId ? isActive : false,
    }, SetOptions(merge: true));
  }

  static Stream<Map<String, dynamic>> listenToChatPresence(String chatId) {
    return FirebaseFirestore.instance
        .collection(AppStrings.chatCollection)
        .doc(chatId)
        .snapshots()
        .map((snapshot) {
          final data = snapshot.data();
          if (data == null) return {};
          return {
            'isSenderActive': data['isSenderActive'],
            'isReceiverActive': data['isReceiverActive'],
          };
        });
  }
}
