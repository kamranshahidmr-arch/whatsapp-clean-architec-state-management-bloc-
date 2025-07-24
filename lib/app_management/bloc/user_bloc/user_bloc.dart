import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/infrastructure/models/user_model/user_model.dart';
import 'package:whatsapp_bloc/infrastructure/services/%20cloudinary_services/cloudinary_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/auth_services/auth_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/hive_services/hive_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/image_picker_services/image_picker_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';

import '../../../utils/Utils/utils.dart';

part 'user_event.dart';

part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final AuthServices authServices;
  final UserServices userServices;
  final NetWorkConfiguration netWorkConfiguration;
  final ImagePickerServices imagePickerServices;

  UserBloc({
    required this.userServices,
    required this.authServices,
    required this.imagePickerServices,
    required this.netWorkConfiguration,
  }) : super(UserState()) {
    on<CreateUserEvent>(_onCreateUserEvent);
    on<SignInUserEvent>(_onSignInUserEvent);
    on<FetchUserEvent>(_onFetchUserEvent);
    on<UpdateUserEvent>(_onUpdateUserEvent);
    on<PickImageEvent>(_pickImageEvent);
    on<ClearSelectedImageEvent>(_clearSelectedImageEvent);
    on<UploadImageEvent>(_uploadImageEvent);
    on<NetworkChangedEvent>(_networkChangedEvent);
    on<UserScannedEvent>(_userScannedEvent);
    on<GetAllUsersExceptCurrentEvent>(_getAllUsersExceptCurrentEvent);
  }

  void _onCreateUserEvent(
    CreateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      if (!netWorkConfiguration.isStreamOnline) {
        emit(UserErrorState(errorMessage: "No internet connection."));
        return;
      }
      emit(UserLoadingState());
      final userCredential = await authServices
          .createUser(event.email, event.password)
          .timeout(
            Duration(seconds: 10),
            onTimeout: () {
              return throw TimeoutException(
                "Request timed out. Please try again later.",
              );
            },
          );
      final userCapitalizeName = Utils.capitalizeFirstLetter(event.userName);
      final deviceToken = await FirebaseMessaging.instance.getToken();
      if (deviceToken == null || deviceToken.isEmpty) {
        return;
      }
      final userModel = UserModel(
        deviceToken: deviceToken,
        uId: userCredential.user!.uid,
        userName: userCapitalizeName,
        userEmail: event.email,
        phoneNumber: event.phoneNumber,
      );

      await userServices.createUser(userModel);
      emit(UserSignedInState());
    } on FirebaseAuthException catch (e) {
      emit(
        UserErrorState(errorMessage: "Firebase authhhhhhhh ${e.toString()}"),
      );
    } on TimeoutException catch (e) {
      emit(UserErrorState(errorMessage: "Time out ${e.message}"));
    } catch (e) {
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }

  void _onSignInUserEvent(
    SignInUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoadingState());
    try {
      final userCredential = await authServices
          .signIn(event.email, event.password)
          .timeout(
            Duration(seconds: 10),
            onTimeout: () {
              return throw TimeoutException(
                "Request timed out. Please try again later.",
              );
            },
          );
      HiveServices.putData(
        "userSession",
        userCredential.user!.uid,
        Utils.userSessionBox,
      );
      emit(UserLoggedInState());
    } on FirebaseAuthException catch (e) {
      emit(UserErrorState(errorMessage: e.toString()));
    } on TimeoutException catch (e) {
      emit(UserErrorState(errorMessage: "${e.message}"));
    } catch (e) {
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }

  void _onFetchUserEvent(FetchUserEvent event, Emitter<UserState> emit) async {
    try {
      if (state is UserNetworkState &&
          (state as UserNetworkState).networkStatus != "Online") {
        final userModelMap = HiveServices.getData(
          "userModel",
          Utils.userDataBox,
        );

        if (userModelMap is Map) {
          final userModelFromHive = UserModel.fromJson(
            Map<String, dynamic>.from(userModelMap),
          );
          emit(UserFetched(userModel: userModelFromHive));
        } else {
          emit(
            UserErrorState(errorMessage: "Invalid user data format in Hive."),
          );
        }
      }
      emit(UserLoadingState());
      final userModel = await userServices.getUser(event.uid).first;
      HiveServices.putData("userModel", userModel.toJson(), Utils.userDataBox);
      emit(UserFetched(userModel: userModel));
    } catch (e) {
      debugPrint("Error fetching user: $e");
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }

  void _onUpdateUserEvent(
    UpdateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      if (!netWorkConfiguration.isStreamOnline) {
        emit(UserErrorState(errorMessage: "No internet connection."));
        return;
      }
      emit(UserLoadingState());
      await userServices.updateUser(event.userModel);
      emit(UserFetched(userModel: event.userModel));
    } catch (e) {
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }

  void _pickImageEvent(PickImageEvent event, Emitter<UserState> emit) async {
    try {
      if (!netWorkConfiguration.isStreamOnline) {
        emit(UserErrorState(errorMessage: "No internet connection."));
        return;
      }
      final file = await imagePickerServices.pickImage(
        onCamera: event.onCamera,
      );

      if (file == null || file.path.isEmpty) {
        return;
      }

      if (state is UserFetched) {
        final currentUser = (state as UserFetched).userModel;
        emit(UserFetched(userModel: currentUser, imageFile: file));
      } else {
        emit(UserErrorState(errorMessage: "User data not available."));
      }
    } catch (e) {
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }

  void _clearSelectedImageEvent(
    ClearSelectedImageEvent event,
    Emitter<UserState> emit,
  ) {
    if (state is UserFetched) {
      final currentUserModel = (state as UserFetched).userModel;
      emit(UserFetched(userModel: currentUserModel, imageFile: null));
    } else {
      emit(UserErrorState(errorMessage: "User data not available."));
    }
  }

  void _uploadImageEvent(
    UploadImageEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      late final UserModel? userModel;
      if (state is UserFetched) {
        userModel = (state as UserFetched).userModel;
      } else {
        emit(UserErrorState(errorMessage: "User data not available."));
        return;
      }
      if (!netWorkConfiguration.isStreamOnline) {
        emit(UserErrorState(errorMessage: "No internet connection."));
        return;
      }
      emit(UserLoadingState());
      final cloudinaryUpload = await CloudinaryServices.uploadImageToCloudinary(
        event.imageFile,
        "whatsapp_bloc",
      );
      final updatedUserModel = userModel!.copyWith(userImage: cloudinaryUpload);
      if (cloudinaryUpload == null) {
        debugPrint("No uploaded to FireStore");
        return;
      } else {
        await userServices.updateUser(updatedUserModel);
      }
      emit(UserFetched(userModel: updatedUserModel));
    } catch (e) {
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }

  void _networkChangedEvent(
    NetworkChangedEvent event,
    Emitter<UserState> emit,
  ) {
    if (!event.isOnline) {
      emit(UserNetworkState(networkStatus: "No internet connect"));
    } else {
      emit(UserNetworkState(networkStatus: "Online"));
    }
  }

  void _userScannedEvent(
    UserScannedEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection(Utils.userCollection)
          .doc(event.scannedData)
          .get();

      if (userDoc.exists) {
        debugPrint("User Data: ${userDoc.data()}");
        if (event.scannedData != null) {
          await event.controller?.pauseCamera();
          event.controller?.dispose();
          Navigator.of(event.context).pop();
          Utils.showToast(message: "Uid ${event.scannedData}");
        }
        // emit(UserScanSuccess(userDoc.data()!));
      } else {
        debugPrint("No user found with this QR code.");
        // emit(UserScanFailure("No user found with this QR code."));
      }
    } catch (e) {
      debugPrint("Failed to fetch user: $e");

      // emit(UserScanFailure("Failed to fetch user: $e"));
    }
  }

  void _getAllUsersExceptCurrentEvent(
    GetAllUsersExceptCurrentEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      if (!netWorkConfiguration.isStreamOnline) {
        emit(UserErrorState(errorMessage: "No internet connection."));
        return;
      }
      emit(UserLoadingState());
      final users = await userServices
          .getAllUsersExceptCurrent(event.currentUserId)
          .first;

      emit(UserFetched(users: users));
    } catch (e) {
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }
}
