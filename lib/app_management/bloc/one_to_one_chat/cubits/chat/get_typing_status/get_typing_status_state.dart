import 'package:equatable/equatable.dart';

import '../../../../../../infrastructure/models/user_model/user_model.dart';

class GetTypingStatusState extends Equatable {
  final int unSeenCount;
  final Map<String, int> unseenCounts;
  final List<TypingUserModel> typingUserModel;
  final UserModel userModel;
  final bool isActiveChat;

  const GetTypingStatusState({
    this.unSeenCount = 0,
    this.unseenCounts = const {},
    this.typingUserModel = const [],
    required this.userModel,
    required this.isActiveChat,
  });

  GetTypingStatusState copyWith({
    int? unSeenCount,
    Map<String, int>? unseenCounts,
    List<TypingUserModel>? typingUserModel,
    UserModel? userModel,
    bool? isActiveChat,
  }) {
    return GetTypingStatusState(
      isActiveChat: isActiveChat ?? this.isActiveChat,
      unSeenCount: unSeenCount ?? this.unSeenCount,
      unseenCounts: unseenCounts ?? this.unseenCounts,
      typingUserModel: typingUserModel ?? this.typingUserModel,
      userModel: userModel ?? this.userModel,
    );
  }

  @override
  List<Object?> get props => [
    unSeenCount,
    unseenCounts,
    typingUserModel,
    userModel,
    isActiveChat
  ];
}
