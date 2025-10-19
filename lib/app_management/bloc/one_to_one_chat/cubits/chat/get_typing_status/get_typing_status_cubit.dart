import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';
import 'package:whatsapp_bloc/infrastructure/models/user_model/user_model.dart';
import 'package:whatsapp_bloc/infrastructure/services/chat_services/chat_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';

import 'get_typing_status_state.dart';

class GetTypingStatusCubit extends Cubit<GetTypingStatusState> {
  final ChatServices chatServices;
  final UserServices userServices;
  Map<String, int> unseenCounts = {};

  GetTypingStatusCubit({required this.chatServices, required this.userServices})
    : super(
        GetTypingStatusState(
          isActiveChat: false,
          unSeenCount: 0,
          typingUserModel: <TypingUserModel>[],
          userModel: UserModel(),
        ),
      );

  void getTypingStatus(String chatId) {
    chatServices.getTypingStatus(chatId).listen((data) {
      emit(state.copyWith(typingUserModel: data));
    });
  }

  void getUnSeenMessageCount(String chatId, String userId) {
    chatServices.listenUnSeenCount(chatId, userId).listen((count) {
      unseenCounts[chatId] = count;
      emit(state.copyWith(unseenCounts: Map.from(unseenCounts)));
    });
  }

  void setIsActiveChat(bool isActive) {
    emit(state.copyWith(isActiveChat: isActive));
  }
}
