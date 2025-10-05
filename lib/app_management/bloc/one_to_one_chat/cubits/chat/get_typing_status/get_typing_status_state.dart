part of 'get_typing_status_cubit.dart';

@immutable
class GetTypingStatusState extends Equatable {
  final List<TypingUserModel> typingUserModel;
  final UserModel userModel;

  const GetTypingStatusState({
    required this.typingUserModel,
    required this.userModel,
  });

  GetTypingStatusState copyWith({
    List<TypingUserModel>? typingUserModel,
    UserModel? userModel,
  }) {
    return GetTypingStatusState(
      userModel: userModel??this.userModel,
      typingUserModel: typingUserModel ?? this.typingUserModel,
    );
  }

  @override
  List<Object?> get props => [typingUserModel,userModel];
}
