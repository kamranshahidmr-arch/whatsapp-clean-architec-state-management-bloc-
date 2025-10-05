part of 'chat_bloc.dart';

@immutable
class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatError extends ChatState {
  final String errorMessage;

  const ChatError({required this.errorMessage});
}

class FetchMessagesLoading extends ChatState {
  const FetchMessagesLoading();
}

class FetchedMessages extends ChatState {
  final List<MessageModel> messageModel;


  const FetchedMessages({required this.messageModel});

  @override
  List<Object?> get props => [messageModel];
}

class TypingStatusUpdated extends ChatState {
  final List<TypingUserModel> typingUsers;

  const TypingStatusUpdated({required this.typingUsers});

  @override
  List<Object?> get props => [typingUsers];
}
