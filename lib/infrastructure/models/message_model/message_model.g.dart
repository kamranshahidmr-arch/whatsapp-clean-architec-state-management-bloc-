// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MessageModelAdapter extends TypeAdapter<MessageModel> {
  @override
  final int typeId = 1;

  @override
  MessageModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MessageModel(
      messageId: fields[1] as String?,
      senderId: fields[2] as String?,
      receiverId: fields[3] as String?,
      message: fields[4] as String?,
      image: fields[5] as String?,
      audio: fields[6] as String?,
      lastMessageTime: fields[7] as DateTime?,
      deletedFor: (fields[8] as List?)?.cast<String>(),
      sync: fields[9] as bool,
      isSeen: fields[10] as bool,
      isDeletedFromEveryone: fields[11] as bool,
      isDelivered: fields[12] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, MessageModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(1)
      ..write(obj.messageId)
      ..writeByte(2)
      ..write(obj.senderId)
      ..writeByte(3)
      ..write(obj.receiverId)
      ..writeByte(4)
      ..write(obj.message)
      ..writeByte(5)
      ..write(obj.image)
      ..writeByte(6)
      ..write(obj.audio)
      ..writeByte(7)
      ..write(obj.lastMessageTime)
      ..writeByte(8)
      ..write(obj.deletedFor)
      ..writeByte(9)
      ..write(obj.sync)
      ..writeByte(10)
      ..write(obj.isSeen)
      ..writeByte(11)
      ..write(obj.isDeletedFromEveryone)
      ..writeByte(12)
      ..write(obj.isDelivered);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
