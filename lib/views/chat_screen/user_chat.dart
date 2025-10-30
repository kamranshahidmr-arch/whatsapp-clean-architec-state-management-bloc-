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
import 'package:whatsapp_bloc/infrastructure/services/chat_services/chat_services.dart';
import 'package:whatsapp_bloc/utils/enums/enums.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';
import 'package:whatsapp_bloc/views/chat_screen/widgets/chat_bubble_custom.dart';
import '../../app_management/bloc/one_to_one_chat/chat_bloc/chat_bloc.dart';
import '../../app_management/bloc/one_to_one_chat/cubits/chat/add_message_list/add_message_list_cubit.dart';
import '../../app_management/bloc/one_to_one_chat/cubits/chat/get_typing_status/get_typing_status_cubit.dart';
import '../../app_management/bloc/one_to_one_chat/cubits/chat/get_typing_status/get_typing_status_state.dart';
import '../../infrastructure/models/user_model/user_model.dart';
import '../../infrastructure/services/chat_presence_manager/chat_presence_manager.dart';
import '../../infrastructure/services/user_services/user_services.dart';
import '../../main.dart';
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
  late GetTypingStatusCubit typingCubit;
  late FocusNode _focusNode;
  final userId = FirebaseAuth.instance.currentUser!.uid;
  bool isMsgSend = false;
  bool isLongPress = false;
  int selectedCount = 0;

  @override
  void initState() {
    super.initState();
    final chatId = Utils.getChatId(widget.receiverId, userId);

    context.read<ChatBloc>().chatServices.markMessagesAsSeen(chatId, userId);
    ChatPresenceManager.setUserActive(
      chatId: chatId,
      currentUserId: userId,
      receiverId: widget.receiverId,
      isActive: true,
    );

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
      ChatServices().getUserStatus(widget.receiverId).listen((data) {
        ChatServices().makeMessagesDelivered(chatId, widget.receiverId, data);
      });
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
      context.read<GetTypingStatusCubit>().getTypingStatus(chatId);
      context.read<GetTypingStatusCubit>().getUnSeenMessageCount(
        chatId,
        userId,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    typingCubit = context.read<GetTypingStatusCubit>();
  }

  @override
  void dispose() {
    final chatId = Utils.getChatId(widget.receiverId, userId);
    ChatPresenceManager.setUserActive(
      chatId: chatId,
      currentUserId: userId,
      receiverId: widget.receiverId,
      isActive: false,
    );
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatId = Utils.getChatId(widget.receiverId, userId);
    return WillPopScope(
      onWillPop: () async {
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
    final chatId = Utils.getChatId(widget.receiverId, userId);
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
            automaticallyImplyLeading: true,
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
                    subtitle: StreamBuilder<UserModel>(
                      stream: getIt.get<UserServices>().getUser(
                        widget.receiverId,
                      ),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Text(
                            "last seen recently",
                            style: context.bodyMedium!.copyWith(
                              color: AppColors.greyColor,
                            ),
                          );
                        }

                        final user = snapshot.data!;
                        if (user.isOnline == true) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                height: 15,
                                width: 15,
                                decoration: BoxDecoration(
                                  color: AppColors.greenColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text("Online"),
                            ],
                          );
                        } else {
                          return Text(
                            Utils.getLastSeenText(user.lastOnline),
                            style: context.bodyMedium!.copyWith(
                              color: AppColors.greyColor,
                            ),
                          );
                        }
                      },
                    ),
                  ),
            actions: selectedCount > 0
                ? [
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        if (selectedCount > 0) {
                          show(context, chatId);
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
    final chatId = Utils.getChatId(widget.receiverId, userId);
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
                      return StreamBuilder(
                        stream: UserServices().getUserStatus(widget.receiverId),
                        builder: (context, snapshot) {
                          final isUserOn = snapshot.data;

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

                              final userIsOn = isUserOn ?? false;

                              bool sent = false;
                              bool delivered = false;
                              bool seen = false;

                              if (isSender) {
                                if (message.message ==
                                    "This message is deleted") {
                                  sent = false;
                                  delivered = false;
                                  seen = false;
                                } else if (message.isSeen == true) {
                                  seen = true;
                                  delivered = true;
                                  sent = true;
                                } else if (userIsOn) {
                                  delivered = true;
                                  sent = true;
                                } else {
                                  sent = true;
                                }
                              }

                              return ChatBubbleCustom(
                                isSeen: seen,

                                isSent: sent,
                                isDelivered: delivered,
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
                  );
                },
              ),
            ),
            StreamBuilder<Map<String, dynamic>>(
              stream: ChatPresenceManager.listenToChatPresence(chatId),
              builder: (context, snapshot) {
                final data = snapshot.data ?? {};

                final isSenderActive = data['isSenderActive'] ?? false;
                final isReceiverActive = data['isReceiverActive'] ?? false;

                final bothActive = isSenderActive && isReceiverActive;

                if (bothActive) {
                  context.read<ChatBloc>().chatServices.markMessagesAsSeen(
                    chatId,
                    userId,
                  );
                }
                return SizedBox.shrink();
              },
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
                      onMsgSend: () async {
                        final chatId = Utils.getChatId(
                          widget.receiverId,
                          userId,
                        );
                        final chatModel = ChatModel(
                          senderId: userId,
                          receiverId: widget.receiverId,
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
                          isDelivered: false,
                          isDeletedFromEveryone: false,
                          isSeen: false,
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
                        await Future.delayed(const Duration(milliseconds: 300));
                        final isOnline = await ChatServices()
                            .getUserStatus(widget.receiverId)
                            .first;
                        debugPrint("isOnline is $isOnline");
                        if (isOnline) {
                          await ChatServices().makeMessagesDelivered(
                            chatId,
                            widget.receiverId,
                            isOnline,
                          );
                        }
                        context
                            .read<GetTypingStatusCubit>()
                            .getUnSeenMessageCount(chatId, userId);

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

  show(BuildContext context, String chatId) {
    final selectedMessages = context
        .read<AddMessageListCubit>()
        .currentMessages;
    final isAllSenderMessages = selectedMessages.every(
      (msg) => msg.senderId == userId,
    );
    return showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text("Delete Messages"),
        message: const Text("Choose an option:"),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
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

          if (isAllSenderMessages)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                final selectedMessages = context
                    .read<AddMessageListCubit>()
                    .currentMessages;

                ChatServices().deleteFromEveryone(chatId, selectedMessages);
                context.read<AddMessageListCubit>().clearMessages();
                Navigator.of(context).pop();
              },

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
