import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:whatsapp_bloc/app_management/bloc/one_to_one_chat/cubits/chat/get_typing_status/get_typing_status_cubit.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/utils/enums/enums.dart';
import 'package:whatsapp_bloc/utils/navigation_transitions/navigation_transitions.dart';
import 'package:whatsapp_bloc/views/chat_screen/user_chat.dart';
import 'package:whatsapp_bloc/views/chat_screen/widgets/chat_list_tile.dart';

import '../../infrastructure/services/chat_services/chat_services.dart';
import '../../utils/Utils/utils.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final currentUserId = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (currentUserId != null) {
        context.read<UserBloc>().add(
          GetAllUsersExceptCurrentEvent(currentUserId: currentUserId!.uid),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat Screen"),
        automaticallyImplyLeading: false,
      ),
      body: _getBody(context),
    );
  }

  Widget _getBody(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserFetched) {
          Utils.hideLoader(context);
        } else if (state is UserErrorState) {
          Utils.hideLoader(context);
          Utils.showToast(message: state.errorMessage);
        }
      },
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<UserBloc, UserState>(
              builder: (context, state) {
                if (state is UserLoadingState) {
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 6,
                    itemBuilder: (_, __) => Utils.shimmerEffect(
                      ChatListTile(listTileType: ListTileType.onLoadingTile),
                    ),
                  );
                }
                final usersModel = state is UserFetched ? state.users : [];
                if (usersModel == null) return SizedBox.shrink();
                return StreamBuilder(stream: ChatServices().getChatDocs(), builder: (context, snapshot) {
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: usersModel.length,
                    itemBuilder: (context, index) {
                      final eachUser = usersModel[index];
                      if (eachUser == null) {
                        return const Text("No user found");
                      }

                      final chatId = Utils.getChatId(
                        eachUser.uId,
                        FirebaseAuth.instance.currentUser!.uid,
                      );
                      context.read<GetTypingStatusCubit>().getUnSeenMessageCount(
                        chatId,
                        FirebaseAuth.instance.currentUser!.uid,
                      );
                      final unseenCounts = context
                          .watch<GetTypingStatusCubit>()
                          .state
                          .unseenCounts;

                      final unseenCount = unseenCounts[chatId] ?? 0;

                      debugPrint(
                        "Unseen count for ${eachUser.userName} ($chatId) is $unseenCount",
                      );

                      return ChatListTile(
                        unSeenCount: unseenCount,
                        isUnSeen: unseenCount > 0,
                        time: "2:15",
                        onTap: () {
                          Utils.routineNaviHelper(
                            route: NavigationTransitions.slideRight(
                              UserChat(
                                userImage: eachUser.userImage != null,
                                imageUrl: eachUser.userImage,
                                receiverId: eachUser.uId,
                                userName: eachUser.userName,
                              ),
                            ),
                            context: context,
                          );
                          context.read<GetTypingStatusCubit>().setIsActiveChat(
                            true,
                          );
                        },
                        isUserImage: eachUser.userImage != null,
                        imageUrl: eachUser.userImage,
                        userName: eachUser.userName,
                      );
                    },
                  );
                },);
              },
            ),
          ),
        ],
      ),
    );
  }
}
