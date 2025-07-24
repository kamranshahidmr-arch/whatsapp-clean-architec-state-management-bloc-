part of 'user_bloc.dart';

@immutable
abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class CreateUserEvent extends UserEvent {
  final String email;
  final String userName;
  final String password;
  final String phoneNumber;

  const CreateUserEvent({
    required this.email,
    required this.phoneNumber,
    required this.userName,
    required this.password,
  });

  @override
  List<Object?> get props => [email, userName, password, phoneNumber];
}

class SignInUserEvent extends UserEvent {
  final String email;
  final String password;

  const SignInUserEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class FetchUserEvent extends UserEvent {
  final String uid;

  const FetchUserEvent({required this.uid});

  @override
  List<Object?> get props => [uid];
}

class UpdateUserEvent extends UserEvent {
  final UserModel userModel;

  const UpdateUserEvent({required this.userModel});

  @override
  List<Object?> get props => [userModel];
}

class PickImageEvent extends UserEvent {
  final bool onCamera;

  const PickImageEvent({required this.onCamera});

  @override
  List<Object?> get props => [onCamera];
}

class UploadImageEvent extends UserEvent {
  final File imageFile;

  const UploadImageEvent({required this.imageFile});

  @override
  List<Object?> get props => [imageFile];
}

class ClearSelectedImageEvent extends UserEvent {
  const ClearSelectedImageEvent();

  @override
  List<Object?> get props => [];
}

class NetworkChangedEvent extends UserEvent {
  final bool isOnline;

  const NetworkChangedEvent({required this.isOnline});

  @override
  List<Object?> get props => [isOnline];
}

class UserScannedEvent extends UserEvent {
  final String? scannedData;
  final QRViewController? controller;
  final BuildContext context;

  const UserScannedEvent({
    this.scannedData,
    this.controller,
    required this.context,
  });

  @override
  List<Object?> get props => [scannedData, controller, context];
}
class GetAllUsersExceptCurrentEvent extends UserEvent {
  final String currentUserId;

  const GetAllUsersExceptCurrentEvent({required this.currentUserId});

  @override
  List<Object?> get props => [currentUserId];
}
