part of 'add_message_list_cubit.dart';

@immutable
sealed class AddMessageListState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class MessageRemoved extends AddMessageListState {
  List<MessageModel> model;

  MessageRemoved({required this.model});

  @override
  List<Object?> get props => [model];
}

final class MessageAdded extends AddMessageListState {
  List<MessageModel> model;

  MessageAdded({required this.model});

  @override
  List<Object?> get props => [model];
}
