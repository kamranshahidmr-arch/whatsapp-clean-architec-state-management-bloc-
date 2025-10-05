import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';
import 'package:whatsapp_bloc/infrastructure/models/user_model/user_model.dart';
import 'package:whatsapp_bloc/infrastructure/services/chat_services/chat_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';

part 'get_typing_status_state.dart';

class GetTypingStatusCubit extends Cubit<GetTypingStatusState> {
  final ChatServices chatServices;
  final UserServices userServices;

  GetTypingStatusCubit({required this.chatServices, required this.userServices})
    : super(
        GetTypingStatusState(
          typingUserModel: <TypingUserModel>[],
          userModel: UserModel(),
        ),
      );

  void getTypingStatus(String chatId) async {
    chatServices.getTypingStatus(chatId).listen((data) {
      emit(state.copyWith(typingUserModel: data));
    });
  }

  void getUser(String userId) async {
    userServices.getUser(userId).listen((userModel) {
      emit(state.copyWith(userModel: userModel));
    });
  }
}
