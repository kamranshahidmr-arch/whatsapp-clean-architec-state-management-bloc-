import 'package:hive/hive.dart';
import 'dart:convert';

import '../../../app_const/app_strings.dart';
import '../user_model/user_model.dart';

part 'chat_model.g.dart';

ChatModel chatModelFromJson(String str) =>
    ChatModel.fromJson(json.decode(str));

String chatModelToJson(ChatModel data) =>
    json.encode(data.toJson(data.chatId.toString()));

@HiveType(typeId: AppStrings.chatModelTypeId)
class ChatModel {
  @HiveField(1)
  final String? chatId;

  @HiveField(2)
  final String? lastMessage;

  @HiveField(3)
  final DateTime? lastMessageTime;

  @HiveField(4)
  final List<TypingUserModel>? typingUsers;

  ChatModel({
    this.chatId,
    this.lastMessage,
    this.lastMessageTime,
    this.typingUsers,
  });

  ChatModel copyWith({
    String? chatId,
    String? lastMessage,
    DateTime? lastMessageTime,
    List<TypingUserModel>? typingUsers,
  }) =>
      ChatModel(
        chatId: chatId ?? this.chatId,
        lastMessage: lastMessage ?? this.lastMessage,
        lastMessageTime: lastMessageTime ?? this.lastMessageTime,
        typingUsers: typingUsers ?? this.typingUsers,
      );

  factory ChatModel.fromJson(Map<String, dynamic> json) => ChatModel(
    chatId: json["chatId"],
    lastMessage: json["lastMessage"],
    lastMessageTime: json["lastMessageTime"] != null
        ? DateTime.tryParse(json["lastMessageTime"].toString())
        : null,
    typingUsers: json["typingUsers"] != null
        ? List<TypingUserModel>.from(
        json["typingUsers"].map((x) => TypingUserModel.fromMap(x)))
        : [],
  );

  Map<String, dynamic> toJson(chatId) => {
    "chatId": chatId,
    "lastMessage": lastMessage,
    "lastMessageTime": lastMessageTime?.toIso8601String(),
    "typingUsers": typingUsers?.map((x) => x.toMap()).toList(),
  };
}