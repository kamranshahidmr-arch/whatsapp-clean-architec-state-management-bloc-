import 'dart:convert';
import 'package:hive/hive.dart';

part 'user_model.g.dart';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) =>
    json.encode(data.toJson(uId: data.uId.toString()));

@HiveType(typeId: 1)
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

  UserModel({
    this.uId,
    this.userName,
    this.userImage,
    this.description,
    this.userEmail,
    this.phoneNumber,
    this.deviceToken,
  });

  UserModel copyWith({
    String? uId,
    String? userName,
    String? userImage,
    String? description,
    String? userEmail,
    String? phoneNumber,
    String? deviceToken,
  }) => UserModel(
    uId: uId ?? this.uId,
    userName: userName ?? this.userName,
    userImage: userImage ?? this.userImage,
    description: description ?? this.description,
    userEmail: userEmail ?? this.userEmail,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    deviceToken: deviceToken ?? this.deviceToken,
  );

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    uId: json["uId"],
    userName: json["userName"],
    userImage: json["userImage"],
    description: json["description"],
    userEmail: json["userEmail"],
    phoneNumber: json["phoneNumber"],
    deviceToken: json["deviceToken"],
  );

  Map<String, dynamic> toJson({String? uId}) => {
    "uId": uId,
    "userName": userName,
    "userImage": userImage,
    "description": description,
    "userEmail": userEmail,
    "phoneNumber": phoneNumber,
    "deviceToken": deviceToken,
  };
}
