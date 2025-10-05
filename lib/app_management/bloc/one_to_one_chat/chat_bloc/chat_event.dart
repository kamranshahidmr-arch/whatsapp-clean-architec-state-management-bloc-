part of 'chat_bloc.dart';

@immutable
sealed class ChatEvent extends Equatable {}

class ChatSendMessageEvent extends ChatEvent {
  final ChatModel chatModel;
  late MessageModel messageModel;

  ChatSendMessageEvent({required this.chatModel, required this.messageModel});

  @override
  List<Object?> get props => [messageModel, chatModel];
}

class FetchMessagesEvent extends ChatEvent {
  final String chatId;
  final String userId;

  FetchMessagesEvent({required this.chatId, required this.userId});

  @override
  List<Object?> get props => [chatId, userId];
}

class TakeChatAndUserId extends ChatEvent {
  final String chatId;
  final String userId;
  final String receiverId;
  final String lastMessage;

  TakeChatAndUserId({
    required this.chatId,
    required this.userId,
    required this.receiverId,
    required this.lastMessage,
  });

  @override
  List<Object?> get props => [chatId, userId];
}

class MessagesDeletedFromMeEvent extends ChatEvent {
  final String chatId;
  final String currentUserId;
  final List<MessageModel> messages;

  MessagesDeletedFromMeEvent({
    required this.chatId,
    required this.currentUserId,
    required this.messages,
  });

  @override
  List<Object?> get props => [chatId, currentUserId, messages];
}

class SetTypingStatus extends ChatEvent {
  final String chatId;
  final String userId;
  final bool isTyping;

  SetTypingStatus({
    required this.chatId,
    required this.userId,
    required this.isTyping,
  });

  @override
  List<Object?> get props => [chatId, userId, isTyping];
}
