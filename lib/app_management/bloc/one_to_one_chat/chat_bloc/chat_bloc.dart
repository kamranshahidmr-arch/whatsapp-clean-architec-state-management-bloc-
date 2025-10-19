import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/infrastructure/models/chat_model/chat_model.dart';
import 'package:whatsapp_bloc/infrastructure/models/message_model/message_model.dart';
import 'package:whatsapp_bloc/infrastructure/services/chat_services/chat_services.dart';

import '../../../../infrastructure/models/user_model/user_model.dart';
import '../../../../main.dart';
import '../cubits/chat/get_typing_status/get_typing_status_cubit.dart';

part 'chat_event.dart';

part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatServices chatServices;
  final NetWorkConfiguration netWorkConfiguration;
  final GetTypingStatusCubit typingCubit;
  ChatModel? _chatModel;
  String _chatId = "";

  String _currentUserId = "";
  String _receiverId = "";

  String get chatId => _chatId;

  String get receiverId => _receiverId;

  ChatModel? get chatModel => _chatModel;

  String get currentUserId => _currentUserId;

  ChatBloc({
    required this.chatServices,
    required this.typingCubit,
    required this.netWorkConfiguration,
  }) : super(ChatState()) {
    on<ChatSendMessageEvent>(_sendMessage);
    on<FetchMessagesEvent>(_fetchMessage);
    on<MessagesDeletedFromMeEvent>(_messageDeletedFromMe);
    on<TakeChatAndUserId>(_takeChatAndUserId);
    on<SetTypingStatus>(_setTypingStatus);
  }

  void _takeChatAndUserId(
    TakeChatAndUserId event,
    Emitter<ChatState> emit,
  ) async {
    _chatId = event.chatId;
    _currentUserId = event.userId;
    _receiverId = event.receiverId;
    _chatModel = ChatModel(
      chatId: _chatId,
      lastMessage: event.lastMessage,
      lastMessageTime: DateTime.now(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastChatId', _chatId);
    await prefs.setString('receiverId', _receiverId);
    await prefs.setString('lastUserId', _currentUserId);
  }

  Future<void> savePendingMessage(MessageModel message) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'pendingMessages_${chatId}_$currentUserId';

    if (message.messageId == null || message.messageId!.isEmpty) {
      debugPrint('Message has no ID. Not saving.');
      return;
    }

    final existing = prefs.getStringList(key) ?? [];

    final allMessages =
        existing.map((e) => MessageModel.fromJson(jsonDecode(e))).toList()
          ..add(message);

    allMessages.sort((a, b) {
      final aTime = a.lastMessageTime?.millisecondsSinceEpoch ?? 0;
      final bTime = b.lastMessageTime?.millisecondsSinceEpoch ?? 0;
      return bTime.compareTo(aTime);
    });

    debugPrint('Messages being saved (sorted descending):');
    for (final m in allMessages) {
      debugPrint(
        'ID: ${m.messageId} | Time: ${m.lastMessageTime?.toIso8601String() ?? 'null'} | Message: ${m.message}',
      );
    }

    final jsonList = allMessages
        .map((m) => jsonEncode(m.toJson(m.messageId)))
        .toList();

    await prefs.setStringList(key, jsonList);

    debugPrint(
      'Saved offline message (sorted by timestamp DESCENDING): ${message.message}',
    );
  }

  void _sendMessage(ChatSendMessageEvent event, Emitter<ChatState> emit) async {
    _chatModel = event.chatModel;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastMessage', event.chatModel.lastMessage ?? "");

    final currentList = state is FetchedMessages
        ? List<MessageModel>.from((state as FetchedMessages).messageModel)
        : <MessageModel>[];

    if (event.messageModel.messageId == null ||
        event.messageModel.messageId!.isEmpty) {
      event.messageModel = event.messageModel.copyWith(
        lastMessageTime: DateTime.now(),
        messageId: const Uuid().v4(),
        sync: false,
      );
    }

    if (!netWorkConfiguration.isStreamOnline) {
      await savePendingMessage(event.messageModel);
      currentList.insert(0, event.messageModel);
      emit(FetchedMessages(messageModel: currentList));
      debugPrint("Offline: Message saved locally.");
      return;
    }

    try {
      await chatServices.sendMessage(event.chatModel, event.messageModel);
      currentList.insert(0, event.messageModel);
      emit(FetchedMessages(messageModel: currentList));
      debugPrint("Online: Message sent to server.");
    } catch (e) {
      emit(ChatError(errorMessage: e.toString()));
    }
  }

  void _fetchMessage(FetchMessagesEvent event, Emitter<ChatState> emit) async {
    final prefs = await SharedPreferences.getInstance();

    final cachedKey = 'cachedMessages_${event.chatId}_${event.userId}';
    final pendingKey = 'pendingMessages_${event.chatId}_${event.userId}';
    // prefs.remove(cachedKey);
    // prefs.remove(pendingKey);

    final cachedJsonList = prefs.getStringList(cachedKey) ?? [];
    final cachedMessages = cachedJsonList
        .map((e) => MessageModel.fromJson(jsonDecode(e)))
        .toList();

    final pendingJsonList = prefs.getStringList(pendingKey) ?? [];
    final pendingMessages = pendingJsonList
        .map((e) => MessageModel.fromJson(jsonDecode(e)))
        .toList();

    pendingMessages.sort((a, b) {
      final aTime = a.lastMessageTime?.millisecondsSinceEpoch ?? 0;
      final bTime = b.lastMessageTime?.millisecondsSinceEpoch ?? 0;
      return bTime.compareTo(aTime);
    });

    List<MessageModel> mergedMessages = [...cachedMessages, ...pendingMessages];

    final seen = <String>{};
    mergedMessages = mergedMessages.where((m) {
      final id = m.messageId ?? '';
      if (seen.contains(id)) return false;
      seen.add(id);
      return true;
    }).toList();

    mergedMessages.sort((a, b) {
      final aTime = a.lastMessageTime?.millisecondsSinceEpoch ?? 0;
      final bTime = b.lastMessageTime?.millisecondsSinceEpoch ?? 0;
      return bTime.compareTo(aTime);
    });

    if (!netWorkConfiguration.isStreamOnline) {
      emit(FetchedMessages(messageModel: mergedMessages));
      debugPrint(
        "Offline: emitted merged cached+pending messages (DESCENDING)",
      );
      return;
    }

    await emit.forEach<List<MessageModel>>(
      chatServices.getMessages(event.chatId, event.userId),
      onData: (messages) {
        final jsonList = messages
            .map((m) => jsonEncode(m.toJson(m.messageId)))
            .toList();
        prefs.setStringList(cachedKey, jsonList);

        final serverMerged = [...messages, ...pendingMessages];

        final seenOnline = <String>{};
        final noDupes = serverMerged.where((m) {
          final id = m.messageId ?? '';
          if (seenOnline.contains(id)) return false;
          seenOnline.add(id);
          return true;
        }).toList();

        noDupes.sort((a, b) {
          final aTime = a.lastMessageTime?.millisecondsSinceEpoch ?? 0;
          final bTime = b.lastMessageTime?.millisecondsSinceEpoch ?? 0;
          return bTime.compareTo(aTime);
        });

        return FetchedMessages(messageModel: noDupes);
      },
      onError: (error, _) => ChatError(errorMessage: error.toString()),
    );
  }

  Future<void> savePendingDeletes(
    String chatId,
    String currentUserId,
    List<MessageModel> messages,
  ) async {
    final pendingKey = 'pendingMessages_${_chatId}_$_currentUserId';
    final prefs = await SharedPreferences.getInstance();
    final pendingJsonList = prefs.getStringList(pendingKey) ?? [];
    final pendingMessages = pendingJsonList
        .map((e) => MessageModel.fromJson(jsonDecode(e)))
        .toList();

    final updatedPending = pendingMessages
        .where(
          (m) => messages.any((deleted) => deleted.messageId == m.messageId),
        )
        .toList();

    await prefs.setStringList(
      pendingKey,
      updatedPending.map((m) => jsonEncode(m.toJson(m.messageId))).toList(),
    );
  }

  void _messageDeletedFromMe(
    MessagesDeletedFromMeEvent event,
    Emitter<ChatState> emit,
  ) async {
    _currentUserId = event.currentUserId;
    _chatId = event.chatId;
    if (state is! FetchedMessages) return;
    final oldMessages = (state as FetchedMessages).messageModel;

    final updatedMessages = oldMessages
        .where((m) => !event.messages.contains(m))
        .toList();
    emit(FetchedMessages(messageModel: updatedMessages));

    if (!netWorkConfiguration.isStreamOnline) {
      await savePendingDeletes(
        event.chatId,
        event.currentUserId,
        event.messages,
      );
      return;
    }

    try {
      for (final message in event.messages) {
        await chatServices.deleteFromMe(
          event.chatId,
          message,
          event.currentUserId,
        );
      }

      await emit.forEach<List<MessageModel>>(
        chatServices.getMessages(event.chatId, event.currentUserId),
        onData: (messages) => FetchedMessages(messageModel: messages),
        onError: (error, _) => ChatError(errorMessage: error.toString()),
      );
    } catch (error) {
      emit(FetchedMessages(messageModel: oldMessages));
      emit(ChatError(errorMessage: error.toString()));
    }
  }

  void _setTypingStatus(SetTypingStatus event, Emitter<ChatState> emit) async {
    if (!netWorkConfiguration.isStreamOnline) {
      debugPrint("Offline: Cannot set typing status.");
      return;
    }

    try {
      await chatServices.setTypingStatus(
        event.isTyping,
        event.chatId,
        event.userId,
      );
      debugPrint("Online: Typing status updated.");
    } catch (e) {
      emit(ChatError(errorMessage: e.toString()));
    }
  }
}
