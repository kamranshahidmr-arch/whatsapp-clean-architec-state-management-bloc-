import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/views/chat_screen/widgets/chat_list_tile.dart';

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
      appBar: AppBar(title: Text("Chat Screen")),
      body: _getBody(context),
    );
  }

  Widget _getBody(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserLoadingState) {
          Utils.showLoader(context);
        } else if (state is UserFetched) {
          Utils.hideLoader(context);
        } else if (state is UserErrorState) {
          Utils.hideLoader(context);
          Utils.showToast(message: state.errorMessage);
        }
      },
      child: Column(
        children: [
          BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              final usersModel = state is UserFetched ? state.users : [];
              return ListView.builder(
                shrinkWrap: true,
                itemCount: usersModel?.length,
                itemBuilder: (context, index) {
                  final eachUser = usersModel?[index];
                  if (eachUser == null) {
                    return const Text("No yser found");
                  }
                  return ChatListTile(
                    imageUrl: eachUser.userImage,
                    userName: eachUser.userName,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
