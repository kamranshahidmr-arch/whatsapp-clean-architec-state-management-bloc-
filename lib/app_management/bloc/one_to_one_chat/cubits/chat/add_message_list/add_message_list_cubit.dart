import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:whatsapp_bloc/infrastructure/models/message_model/message_model.dart';

part 'add_message_list_state.dart';

class AddMessageListCubit extends Cubit<AddMessageListState> {
  AddMessageListCubit() : super(MessageAdded(model: []));

  List<MessageModel> get currentMessages {
    if (state is MessageAdded) {
      return List<MessageModel>.from((state as MessageAdded).model);
    } else if (state is MessageRemoved) {
      return List<MessageModel>.from((state as MessageRemoved).model);
    }
    return [];
  }

  void addMessage(MessageModel message) {
    final updated = List<MessageModel>.from(currentMessages)..add(message);
    emit(MessageAdded(model: updated));
  }

  void removeMessage(MessageModel message) {
    final updated = List<MessageModel>.from(currentMessages)..remove(message);
    emit(MessageRemoved(model: updated));
  }

  bool messageContain(MessageModel message) =>
      currentMessages.contains(message);

  void clearMessages() {
    emit(MessageRemoved(model: []));
    emit(MessageAdded(model: []));
  }
}
