part of 'user_bloc.dart';

class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserLoadingState extends UserState {
  const UserLoadingState();
}

class UserSignedInState extends UserState {
  const UserSignedInState();
}

class UserLoggedInState extends UserState {
  const UserLoggedInState();
}

class UserFetched extends UserState {
  final UserModel? userModel;
  final File? imageFile;
  final List<UserModel>? users;

  const UserFetched({this.userModel, this.imageFile, this.users});

  @override
  List<Object?> get props => [userModel, imageFile,users];
}

class UserErrorState extends UserState {
  final String errorMessage;

  const UserErrorState({required this.errorMessage});
}

class UserNetworkState extends UserState {
  final String? networkStatus;

  const UserNetworkState({this.networkStatus});

  @override
  List<Object?> get props => [networkStatus];
}
