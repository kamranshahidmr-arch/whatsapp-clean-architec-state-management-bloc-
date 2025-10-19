// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChatModelAdapter extends TypeAdapter<ChatModel> {
  @override
  final int typeId = 2;

  @override
  ChatModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChatModel(
      chatId: fields[1] as String?,
      lastMessage: fields[2] as String?,
      lastMessageTime: fields[3] as DateTime?,
      typingUsers: (fields[4] as List?)?.cast<TypingUserModel>(),
      unSeenMessagesCount: fields[5] as int,
      isSenderActive: fields[6] as bool,
      isReceiverActive: fields[7] as bool,
      senderId: fields[8] as String?,
      receiverId: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ChatModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(1)
      ..write(obj.chatId)
      ..writeByte(2)
      ..write(obj.lastMessage)
      ..writeByte(3)
      ..write(obj.lastMessageTime)
      ..writeByte(4)
      ..write(obj.typingUsers)
      ..writeByte(5)
      ..write(obj.unSeenMessagesCount)
      ..writeByte(6)
      ..write(obj.isSenderActive)
      ..writeByte(7)
      ..write(obj.isReceiverActive)
      ..writeByte(8)
      ..write(obj.senderId)
      ..writeByte(9)
      ..write(obj.receiverId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
