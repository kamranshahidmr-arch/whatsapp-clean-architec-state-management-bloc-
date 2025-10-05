import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/custom_widgets/custom_text_form_field.dart';
import 'package:whatsapp_bloc/generated/assets.dart';
import 'package:whatsapp_bloc/infrastructure/models/chat_model/chat_model.dart';
import 'package:whatsapp_bloc/infrastructure/models/message_model/message_model.dart';
import 'package:whatsapp_bloc/utils/enums/enums.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';
import 'package:whatsapp_bloc/views/chat_screen/widgets/chat_bubble_custom.dart';
import '../../app_management/bloc/one_to_one_chat/chat_bloc/chat_bloc.dart';
import '../../app_management/bloc/one_to_one_chat/cubits/chat/add_message_list/add_message_list_cubit.dart';
import '../../app_management/bloc/one_to_one_chat/cubits/chat/get_typing_status/get_typing_status_cubit.dart';
import '../../infrastructure/models/user_model/user_model.dart';
import '../../utils/Utils/utils.dart';
import 'package:flutter_typing_indicator/flutter_typing_indicator.dart';

class UserChat extends StatefulWidget {
  final String receiverId;
  final String userName;
  final bool userImage;
  final String? imageUrl;

  const UserChat({
    super.key,
    required this.receiverId,
    required this.userName,
    this.userImage = false,
    this.imageUrl,
  });

  @override
  State<UserChat> createState() => _UserChatState();
}

class _UserChatState extends State<UserChat> {
  late TextEditingController _messageController;
  late FocusNode _focusNode;
  final userId = FirebaseAuth.instance.currentUser!.uid;
  bool isMsgSend = false;
  bool isLongPress = false;
  int selectedCount = 0;

  @override
  void initState() {
    super.initState();
    final chatId = Utils.getChatId(widget.receiverId, userId);
    _messageController = TextEditingController();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        setState(() {
          isMsgSend = false;
        });

        context.read<ChatBloc>().add(
          SetTypingStatus(chatId: chatId, userId: userId, isTyping: false),
        );
      }
    });
    _messageController.addListener(() {
      final isTyping = _messageController.text.trim().isNotEmpty;

      setState(() {
        isMsgSend = isTyping;
      });
      debugPrint("IsTyping is $isTyping");

      context.read<ChatBloc>().add(
        SetTypingStatus(chatId: chatId, userId: userId, isTyping: isTyping),
      );
      context.read<GetTypingStatusCubit>().getTypingStatus(chatId);
    });
    Future.microtask(() async {
      final prefs = await SharedPreferences.getInstance();
      final lastMessage = prefs.getString('lastMessage');
      final chatId = Utils.getChatId(widget.receiverId, userId);
      context.read<ChatBloc>().add(
        FetchMessagesEvent(chatId: chatId, userId: userId),
      );

      context.read<ChatBloc>().add(
        TakeChatAndUserId(
          lastMessage: lastMessage ?? "",
          chatId: chatId,
          userId: userId,
          receiverId: widget.receiverId,
        ),
      );
      debugPrint("IsMsg send $isMsgSend");
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final chatId = Utils.getChatId(widget.receiverId, userId);
        if (isLongPress) {
          setState(() {
            isLongPress = false;
          });
          context.read<AddMessageListCubit>().clearMessages();
          return true;
        }
        context.read<ChatBloc>().add(
          SetTypingStatus(chatId: chatId, userId: userId, isTyping: false),
        );
        return true;
      },
      child: Scaffold(appBar: _appBar(context), body: _getBody(context)),
    );
  }

  PreferredSizeWidget _appBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: BlocBuilder<AddMessageListCubit, AddMessageListState>(
        builder: (context, state) {
          if (state is MessageAdded) {
            selectedCount = state.model.length;
          } else if (state is MessageRemoved) {
            selectedCount = state.model.length;
          } else {
            selectedCount = 0;
          }

          return AppBar(
            scrolledUnderElevation: 0,
            centerTitle: false,
            title: selectedCount > 0
                ? Text(
                    '$selectedCount selected',
                    style: Theme.of(context).textTheme.titleMedium,
                  )
                : ListTile(
                    leading: widget.userImage
                        ? SizedBox(
                            width: 50,
                            height: 50,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: CachedNetworkImage(
                                imageUrl: widget.imageUrl ?? "",
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : const CircleAvatar(
                            radius: 25,
                            backgroundImage: AssetImage(Assets.imagesDownload),
                          ),
                    title: Text(
                      widget.userName,
                      style: context.displayMedium!.copyWith(
                        color: AppColors.blackColor,
                      ),
                    ),
                    subtitle: Text(
                      "Tap here for more info",
                      style: context.bodyMedium!.copyWith(
                        color: AppColors.greyColor,
                      ),
                    ),
                  ),
            actions: selectedCount > 0
                ? [
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        if (selectedCount > 0) {
                          show(context);
                        }
                      },
                    ),
                  ]
                : null,
          );
        },
      ),
    );
  }

  Widget _getBody(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatBloc, ChatState>(
          listener: (context, state) {
            if (state is ChatError) {
              Utils.showToast(message: state.errorMessage);
            }
          },
        ),
        BlocListener<GetTypingStatusCubit, GetTypingStatusState>(
          listener: (context, state) {
            if (state is GetTypingStatusState) {}
          },
        ),
      ],
      child: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: Image.asset(Assets.imagesRectangle).image,
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            20.height,
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) {
                  final messages = state is FetchedMessages
                      ? state.messageModel
                      : <MessageModel>[];
                  return BlocBuilder<AddMessageListCubit, AddMessageListState>(
                    builder: (context, state) {
                      return ListView.builder(
                        reverse: true,
                        itemCount: messages.length,
                        physics: BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          final isSender = message.senderId == userId;
                          final selected = context
                              .watch<AddMessageListCubit>()
                              .currentMessages
                              .contains(message);
                          return ChatBubbleCustom(
                            isMessageGreen: selected,
                            onPress: () {
                              if (isLongPress) {
                                final exist = context
                                    .read<AddMessageListCubit>()
                                    .messageContain(message);
                                if (exist) {
                                  context
                                      .read<AddMessageListCubit>()
                                      .removeMessage(message);
                                } else {
                                  context
                                      .read<AddMessageListCubit>()
                                      .addMessage(message);
                                }
                              }
                            },

                            onLongPress: () {
                              setState(() {
                                if (!isLongPress) {
                                  isLongPress = true;
                                  context
                                      .read<AddMessageListCubit>()
                                      .addMessage(message);
                                } else {
                                  isLongPress = false;
                                  context
                                      .read<AddMessageListCubit>()
                                      .clearMessages();
                                }
                              });
                            },

                            isSender: isSender,
                            message: message.message ?? "hhh",
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
            BlocBuilder<GetTypingStatusCubit, GetTypingStatusState>(
              builder: (context, state) {
                final otherTypingUsers = state.typingUserModel
                    .where((u) => u.userId != userId)
                    .toList();

                if (otherTypingUsers.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Align(
                  alignment: Alignment.topLeft,
                  child: TypingIndicator(
                    backgroundColor: AppColors.blackColor.withValues(
                      alpha: 0.1,
                    ),
                  ),
                ).onlyPadding(left: 20, bottom: 10);
              },
            ),

            Container(
              color: AppColors.whiteColor,
              height: 90,
              width: double.infinity,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.add, color: AppColors.blueColor),
                  ),
                  SizedBox(
                    width: 250,
                    child: CustomTextFormField(
                      focusNode: _focusNode,
                      isMsgSend: isMsgSend,
                      onDocumentSend: () {},
                      onMsgSend: () {
                        final chatId = Utils.getChatId(
                          widget.receiverId,
                          userId,
                        );

                        final chatModel = ChatModel(
                          typingUsers: [
                            TypingUserModel(userId: userId, isTyping: false),
                            TypingUserModel(
                              userId: widget.receiverId,
                              isTyping: false,
                            ),
                          ],
                          chatId: chatId,
                          lastMessage: _messageController.text,
                          lastMessageTime: DateTime.now(),
                        );
                        final messageModel = MessageModel(
                          sync: false,
                          lastMessageTime: DateTime.now(),
                          message: _messageController.text,
                          senderId: userId,
                          receiverId: widget.receiverId,
                        );
                        context.read<ChatBloc>().add(
                          ChatSendMessageEvent(
                            chatModel: chatModel,
                            messageModel: messageModel,
                          ),
                        );
                        _messageController.clear();
                      },
                      isUpdateField: IsUpdateField.messageField,
                      controller: _messageController,
                      hintText: "Type a message",
                    ),
                  ),
                ],
              ).onlyPadding(bottom: 20),
            ),
          ],
        ),
      ),
    );
  }

  show(BuildContext context) {
    return showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text("Delete Messages"),
        message: const Text("Choose an option:"),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              final selectedMessages = context
                  .read<AddMessageListCubit>()
                  .currentMessages;
              final chatId = Utils.getChatId(widget.receiverId, userId);

              context.read<ChatBloc>().add(
                MessagesDeletedFromMeEvent(
                  chatId: chatId,
                  currentUserId: userId,
                  messages: selectedMessages,
                ),
              );

              context.read<AddMessageListCubit>().clearMessages();
              Navigator.of(context).pop();
            },
            child: Text(
              "Delete from me",
              style: context.displayMedium!.copyWith(
                color: AppColors.blueColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {},
            child: const Text("Delete for everyone"),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            "Cancel",
            style: context.displayMedium!.copyWith(
              color: AppColors.redColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
