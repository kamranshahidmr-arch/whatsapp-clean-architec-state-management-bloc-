import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:whatsapp_bloc/infrastructure/models/chat_model/chat_model.dart';
import 'package:whatsapp_bloc/infrastructure/models/message_model/message_model.dart';
import 'package:whatsapp_bloc/infrastructure/repo/chat_repo/chat_repo.dart';

import '../../../app_const/app_strings.dart';
import '../../models/user_model/user_model.dart';

class ChatServices extends ChatRepo {
  @override
  Future<void> sendMessage(
    ChatModel chatModel,
    MessageModel messageModel,
  ) async {
    final chatCollection = FirebaseFirestore.instance
        .collection(AppStrings.chatCollection)
        .doc(chatModel.chatId);
    await chatCollection.set(chatModel.toJson(chatCollection.id.toString()));
    final messageCollection = chatCollection
        .collection(AppStrings.messageCollection)
        .doc();
    await messageCollection.set(messageModel.toJson(messageCollection.id));
  }

  @override
  Stream<List<MessageModel>> getMessages(String chatId, String currentUser) {
    final messageCollection = FirebaseFirestore.instance
        .collection(AppStrings.chatCollection)
        .doc(chatId)
        .collection(AppStrings.messageCollection)
        .orderBy('lastMessageTime', descending: true);

    return messageCollection.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => MessageModel.fromJson(doc.data()))
          .where((msg) => !(msg.deletedFor?.contains(currentUser) ?? false))
          .toList(),
    );
  }

  @override
  Future<void> deleteFromMe(
    String chatId,
    MessageModel messageModel,
    String currentUser,
  ) async {
    final messageCollection = FirebaseFirestore.instance
        .collection(AppStrings.chatCollection)
        .doc(chatId)
        .collection(AppStrings.messageCollection)
        .doc(messageModel.messageId);
    List<String> deletedFor = messageModel.deletedFor ?? [];
    if (!deletedFor.contains(currentUser)) {
      deletedFor.add(currentUser);
    }
    await messageCollection.set({
      'deletedFor': deletedFor,
    }, SetOptions(merge: true));
  }

  Future<void> setTypingStatus(
    bool isTyping,
    String chatId,
    String userId,
  ) async {
    final docRef = FirebaseFirestore.instance
        .collection(AppStrings.chatCollection)
        .doc(chatId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      List<dynamic> typingList = [];

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        typingList = List.from(data['typingUsers'] ?? []);
      }

      final models = typingList
          .map((e) => TypingUserModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();

      final index = models.indexWhere((u) => u.userId == userId);

      if (index != -1) {
        models[index] = models[index].copyWith(isTyping: isTyping);
      } else {
        models.add(TypingUserModel(userId: userId, isTyping: isTyping));
      }

      final updatedList = models.map((m) => m.toMap()).toList();

      if (snapshot.exists) {
        transaction.update(docRef, {'typingUsers': updatedList});
      } else {
        transaction.set(docRef, {'typingUsers': updatedList});
      }
    });
  }

  Stream<List<TypingUserModel>> getTypingStatus(String chatId) {
    final docRef = FirebaseFirestore.instance
        .collection(AppStrings.chatCollection)
        .doc(chatId);

    return docRef.snapshots().map((snapshot) {
      if (!snapshot.exists) return <TypingUserModel>[];

      final data = snapshot.data();
      final typingList = (data?['typingUsers'] ?? []) as List;

      final parsedList = typingList
          .where((e) => (e as Map<String, dynamic>)['isTyping'] == true)
          .map((e) {
            return TypingUserModel.fromMap(Map<String, dynamic>.from(e));
          })
          .toList();

      return parsedList;
    });
  }
}
