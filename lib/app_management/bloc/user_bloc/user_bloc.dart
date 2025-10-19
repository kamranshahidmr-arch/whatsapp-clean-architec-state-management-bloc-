import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/infrastructure/models/user_model/user_model.dart';
import 'package:whatsapp_bloc/infrastructure/services/%20cloudinary_services/cloudinary_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/auth_services/auth_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/hive_services/hive_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/image_picker_services/image_picker_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';

import '../../../../app_const/app_strings.dart';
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
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final deviceToken = await messaging.getToken();

      debugPrint("FCM Token: $deviceToken");
      final userModel = UserModel(
        isOnline: false,
        deviceToken: "",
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
      debugPrint("Error creating user: $e");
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
      NetWorkConfiguration.updateUserNetworkStatus(isOnline: true);
      HiveServices.putData<String>(
        "userSession",
        userCredential.user!.uid,
        AppStrings.userSessionBox,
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
        final userModel = HiveServices.getData<UserModel>(
          "userModel",
          AppStrings.userDataBox,
        );
        debugPrint("User data from hive: ${userModel?.toJson().toString()}");

        emit(UserFetched(userModel: userModel));
      }
      emit(UserLoadingState());
      final userModel = await userServices.getUser(event.uid).first;
      HiveServices.putData<UserModel>(
        "userModel",
        userModel,
        AppStrings.userDataBox,
      );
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
      final currentUserId = (state is UserFetched
          ? (state as UserFetched).userModel?.uId
          : null);

      final updatedUser = event.userModel.copyWith(uId: currentUserId);

      if (!netWorkConfiguration.isStreamOnline) {
        if (updatedUser.uId == null || updatedUser.uId!.isEmpty) {
          debugPrint("Missing UID, not saving offline update.");
          emit(
            UserErrorState(
              errorMessage: "Missing user ID, cannot store offline update.",
            ),
          );
          return;
        }

        final prefs = await SharedPreferences.getInstance();
        final data = updatedUser.toJson();
        prefs.setString('pendingUserUpdate', jsonEncode(data));
        final prefData = prefs.getString("pendingUserUpdate");
        debugPrint("User update saved for offline sync: $prefData");
        return;
      }

      emit(UserLoadingState());
      await userServices.updateUser(updatedUser);
      emit(UserFetched(userModel: updatedUser));
    } catch (e) {
      debugPrint("Error updating user: $e");
      emit(UserErrorState(errorMessage: "An unexpected error occurred. $e"));
    }
  }

  void _pickImageEvent(PickImageEvent event, Emitter<UserState> emit) async {
    try {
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
      Utils.showToast(message: "Offline");
    } else {
      Utils.showToast(message: "Online", color: AppColors.greenColor);
    }
  }

  void _userScannedEvent(
    UserScannedEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection(AppStrings.userCollection)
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
      } else {
        debugPrint("No user found with this QR code.");
      }
    } catch (e) {
      debugPrint("Failed to fetch user: $e");
    }
  }

  void _getAllUsersExceptCurrentEvent(
    GetAllUsersExceptCurrentEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      if (!netWorkConfiguration.isStreamOnline) {
        emit(UserLoadingState());
        final raw = HiveServices.getData<dynamic>(
          "getUser",
          AppStrings.getUsersBox,
        );
        final prefData = raw == null ? null : (raw as List).cast<UserModel>();

        if (prefData != null) {
          emit(UserFetched(users: prefData));
        } else {
          emit(UserErrorState(errorMessage: "No cached users available."));
        }
        return;
      } else {
        emit(UserLoadingState());
        await emit.forEach<List<UserModel>>(
          userServices.getAllUsersExceptCurrent(event.currentUserId),
          onData: (users) {
            HiveServices.putData<dynamic>(
              "getUser",
              users,
              AppStrings.getUsersBox,
            );

            return UserFetched(users: users);
          },
          onError: (_, __) =>
              UserErrorState(errorMessage: "Error loading users"),
        );
      }
    } catch (e) {
      debugPrint("Error fetching all users: $e");
      emit(UserErrorState(errorMessage: "An unexpected error occurred."));
    }
  }
}
