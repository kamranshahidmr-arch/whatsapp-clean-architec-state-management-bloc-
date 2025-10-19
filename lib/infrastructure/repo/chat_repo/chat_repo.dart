import 'package:whatsapp_bloc/infrastructure/models/chat_model/chat_model.dart';
import 'package:whatsapp_bloc/infrastructure/models/message_model/message_model.dart';

abstract class ChatRepo {
  Future<void> sendMessage(ChatModel chatModel, MessageModel messageModel);

  Stream<List<MessageModel>> getMessages(String chatId, String currentUser);

  Future<void> markMessagesAsSeen(String chatId, String currentUser);

  Future<void> deleteFromMe(
    String chatId,
    MessageModel messageModel,
    String userId,
  );
}
