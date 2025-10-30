// To parse this JSON data, do
//
//     final messageModel = messageModelFromJson(jsonString);

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'dart:convert';

import '../../../app_const/app_strings.dart';

part 'message_model.g.dart';

MessageModel messageModelFromJson(String str) =>
    MessageModel.fromJson(json.decode(str));

String messageModelToJson(MessageModel data) =>
    json.encode(data.toJson(data.messageId.toString()));

@HiveType(typeId: AppStrings.messageModelTypeId)
class MessageModel extends Equatable {
  @HiveField(1)
  final String? messageId;

  @HiveField(2)
  final String? senderId;

  @HiveField(3)
  final String? receiverId;

  @HiveField(4)
  final String? message;

  @HiveField(5)
  final String? image;

  @HiveField(6)
  final String? audio;

  @HiveField(7)
  final DateTime? lastMessageTime;

  @HiveField(8)
  final List<String>? deletedFor;

  @HiveField(9)
  final bool sync;

  @HiveField(10)
  final bool isSeen;

  @HiveField(11)
  final bool isDeletedFromEveryone;

  @HiveField(12)
  final bool isDelivered;

  const MessageModel({
    this.messageId,
    this.senderId,
    this.receiverId,
    this.message,
    this.image,
    this.audio,
    this.lastMessageTime,
    this.deletedFor,
    this.sync = false,
    this.isSeen = false,
    this.isDeletedFromEveryone = false,
    this.isDelivered = false,
  });

  MessageModel copyWith({
    String? messageId,
    String? senderId,
    String? receiverId,
    String? message,
    String? image,
    String? audio,
    DateTime? lastMessageTime,
    List<String>? deletedFor,
    bool? sync,
    bool? isSeen,
    bool? isDeletedFromEveryone,
    bool? isDelivered,
  }) =>
      MessageModel(
        messageId: messageId ?? this.messageId,
        senderId: senderId ?? this.senderId,
        receiverId: receiverId ?? this.receiverId,
        message: message ?? this.message,
        image: image ?? this.image,
        audio: audio ?? this.audio,
        lastMessageTime: lastMessageTime ?? this.lastMessageTime,
        deletedFor: deletedFor ?? this.deletedFor,
        sync: sync ?? this.sync,
        isSeen: isSeen ?? this.isSeen,
        isDeletedFromEveryone:
        isDeletedFromEveryone ?? this.isDeletedFromEveryone,
        isDelivered: isDelivered ?? this.isDelivered,
      );

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    messageId: json["messageId"],
    senderId: json["senderId"],
    receiverId: json["receiverId"],
    message: json["message"],
    image: json["Image"],
    audio: json["audio"],
    lastMessageTime: json["lastMessageTime"] != null
        ? DateTime.tryParse(json["lastMessageTime"].toString())
        : null,
    deletedFor: json["deletedFor"] != null
        ? List<String>.from(json["deletedFor"])
        : null,
    sync: json["sync"] ?? false,
    isSeen: json["isSeen"] ?? false,
    isDeletedFromEveryone: json["isDeletedFromEveryone"] ?? false,
    isDelivered: json["isDelivered"] ?? false,
  );

  Map<String, dynamic> toJson(messageId) => {
    "messageId": messageId,
    "senderId": senderId,
    "receiverId": receiverId,
    "message": message,
    "Image": image,
    "audio": audio,
    "lastMessageTime": lastMessageTime?.toIso8601String(),
    "deletedFor": deletedFor,
    "sync": sync,
    "isSeen": isSeen,
    "isDeletedFromEveryone": isDeletedFromEveryone,
    "isDelivered": isDelivered,
  };

  @override
  List<Object?> get props =>
      [messageId, sync, isSeen, isDeletedFromEveryone, isDelivered];
}
