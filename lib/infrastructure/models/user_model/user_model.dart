import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../app_const/app_strings.dart';

part 'user_model.g.dart';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) =>
    json.encode(data.toJson(uId: data.uId.toString()));

@HiveType(typeId: AppStrings.userModelTypeId)
class UserModel {
  @HiveField(1)
  final String? uId;

  @HiveField(2)
  final String? userName;

  @HiveField(3)
  final String? userImage;

  @HiveField(4)
  final String? description;

  @HiveField(5)
  final String? userEmail;

  @HiveField(6)
  final String? phoneNumber;

  @HiveField(7)
  final String? deviceToken;

  @HiveField(8)
  final bool? status;

  @HiveField(9)
  final DateTime? lastOnline;

  @HiveField(10)
  final bool? isOnline;

  UserModel({
    this.uId,
    this.userName,
    this.userImage,
    this.description,
    this.userEmail,
    this.phoneNumber,
    this.deviceToken,
    this.status,
    this.lastOnline,
    this.isOnline,
  });

  UserModel copyWith({
    String? uId,
    String? userName,
    String? userImage,
    String? description,
    String? userEmail,
    String? phoneNumber,
    String? deviceToken,
    bool? status,
    DateTime? lastOnline,
    bool? isOnline,
  }) => UserModel(
    uId: uId ?? this.uId,
    userName: userName ?? this.userName,
    userImage: userImage ?? this.userImage,
    description: description ?? this.description,
    userEmail: userEmail ?? this.userEmail,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    deviceToken: deviceToken ?? this.deviceToken,
    status: status ?? this.status,
    lastOnline: lastOnline ?? this.lastOnline,
    isOnline: isOnline ?? this.isOnline,
  );

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    uId: json["uId"],
    userName: json["userName"],
    userImage: json["userImage"],
    description: json["description"],
    userEmail: json["userEmail"],
    phoneNumber: json["phoneNumber"],
    deviceToken: json["deviceToken"],
    status: json["status"],
    lastOnline: json["lastOnline"] == null
        ? null
        : DateTime.parse(json["lastOnline"]),
    isOnline: json["isOnline"],
  );

  Map<String, dynamic> toJson({String? uId}) => {
    "uId": uId ?? this.uId,
    "userName": userName,
    "userImage": userImage,
    "description": description,
    "userEmail": userEmail,
    "phoneNumber": phoneNumber,
    "deviceToken": deviceToken,
    "status": status,
    "lastOnline": lastOnline?.toIso8601String(),
    "isOnline": isOnline,
  };
}

class TypingUserModel {
  final String userId;

  // final String userName;
  final bool isTyping;

  TypingUserModel({
    required this.userId,
    // required this.userName,
    required this.isTyping,
  });

  Map<String, dynamic> toMap() => {
    'userId': userId,
    // 'userName': userName,
    'isTyping': isTyping,
  };

  factory TypingUserModel.fromMap(Map<String, dynamic> map) {
    return TypingUserModel(
      userId: map['userId'] as String,
      // userName: map['userName'] as String,
      isTyping: map['isTyping'] as bool,
    );
  }

  TypingUserModel copyWith({String? userId, String? userName, bool? isTyping}) {
    return TypingUserModel(
      userId: userId ?? this.userId,
      // userName: userName ?? this.userName,
      isTyping: isTyping ?? this.isTyping,
    );
  }

  @override
  String toString() => 'TypingUserModel(userId: $userId,  isTyping: $isTyping)';
}
