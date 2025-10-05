import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/custom_widgets/custom_text_form_field.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/utils/enums/enums.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';
import 'package:whatsapp_bloc/views/settings_screen/edit_profile_screen/qr_scanner_screen.dart';
import 'package:whatsapp_bloc/views/settings_screen/edit_profile_screen/widgets/custom_edit_profile_container.dart';

import '../../../infrastructure/models/user_model/user_model.dart';
import '../../../utils/Utils/utils.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with TickerProviderStateMixin {
  final user = FirebaseAuth.instance.currentUser;

  // final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  late AnimationController _controller;

  // QRViewController? controller;
  // Barcode? result;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    _controller.forward();

    Future.microtask(() {
      final userBloc = context.read<UserBloc>();
      // NetWorkConfiguration.monitorNetwork(userBloc);
      context.read<UserBloc>().add(FetchUserEvent(uid: user!.uid));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _getBody(context));
  }

  Widget _getBody(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserLoadingState) {
          Utils.showLoader(context);
        } else if (state is UserErrorState) {
          Utils.hideLoader(context);
          Utils.showToast(message: state.errorMessage);
        } else if (state is UserNetworkState) {
          debugPrint(
            "Network Status from edit profile: ${state.networkStatus}",
          );
        }
      },
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: 15.paddingHorizontal,
                    child: GestureDetector(
                      onTap: () {
                        if (_isExiting) return;

                        setState(() => _isExiting = true);
                        _controller.reverse().then((_) {
                          Navigator.pop(context);
                        });
                      },
                      child:
                          Row(
                                children: [
                                  Icon(
                                    Icons.arrow_back_ios,
                                    color: AppColors.blueColor,
                                  ),
                                  Text(
                                    "Settings",
                                    style: context.bodyMedium!.copyWith(
                                      color: AppColors.blueColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                              .animate(controller: _controller)
                              .fade(duration: 500.ms)
                              .slideX(begin: -0.5),
                    ),
                  ),
                  Padding(
                    padding: 20.paddingHorizontal + 10.paddingVertical,
                    child:
                        Text(
                              "Edit Profile",
                              style: context.displayMedium!.copyWith(
                                color: AppColors.blackColor,
                              ),
                            )
                            .animate(controller: _controller)
                            .fade(duration: 500.ms)
                            .slideY(begin: -0.5),
                  ),
                ],
              ),
              BlocBuilder<UserBloc, UserState>(
                buildWhen: (_, current) => current is UserFetched,
                builder: (context, state) {
                  if (state is! UserFetched) {
                    return const SizedBox.shrink();
                  }
                  final userModel = state.userModel;
                  final userImagePickedLocal = state.imageFile;
                  if (userModel == null) return const SizedBox.shrink();
                  final userImage = userModel.userImage;
                  final userName = userModel.userName;
                  final phoneNumber = userModel.phoneNumber;
                  final description = userModel.description;
                  if (userImagePickedLocal != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      uploadPicture(context, userImagePickedLocal);
                    });
                  }

                  return Column(
                    children: [
                      CustomEditProfileContainer(
                            onTap: () => showPicture(context, userModel.uId),
                            onEditPressed: () =>
                                showForEditName(context, userName),
                            imageUrl: userImage,
                            userName: userName,
                            isLocalImage: userImagePickedLocal != null,
                            localImagePath: userImagePickedLocal?.path,
                          )
                          .animate(controller: _controller)
                          .fade(duration: 500.ms)
                          .slideY(begin: 0.5),
                      20.height,
                      CustomEditProfileContainer(
                            phoneNumber: phoneNumber,
                            editProfileType: EditProfileType.onPhoneNumber,
                          )
                          .animate(controller: _controller)
                          .fade(duration: 500.ms)
                          .slideX(begin: -0.5),
                      20.height,
                      CustomEditProfileContainer(
                            onTap: () {
                              showForEditDescription(context, description);
                            },
                            description: description,
                            editProfileType: EditProfileType.onDescription,
                          )
                          .animate(controller: _controller)
                          .fade(duration: 500.ms)
                          .slideX(begin: 0.5),
                      if (userModel.deviceToken != null &&
                          userModel.deviceToken!.isNotEmpty) ...[
                        30.height,
                        QrImageView(
                          data: userModel.uId ?? "",
                          version: QrVersions.auto,
                          size: 150.0,
                          backgroundColor: Colors.white,
                        ),
                        TextButton(
                          onPressed: () {
                            Utils.naviHelper(context, QRScannerScreen());
                          },
                          child: Text("Or want to scan qr"),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  showForEditName(BuildContext context, userName) {
    final TextEditingController textEditingController = TextEditingController(
      text: userName,
    );
    return showModalBottomSheet(
      isScrollControlled: true,
      enableDrag: true,
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              return SizedBox(
                height: 100,
                width: double.infinity,
                child: CustomTextFormField(
                  onTap: () {
                    if (textEditingController.text.isEmpty) {
                      return;
                    } else if (textEditingController.text == userName) {
                      Utils.showToast(message: "Nothing to Change");
                      Navigator.pop(context);
                      return;
                    }

                    final userModel = state is UserFetched
                        ? state.userModel
                        : null;
                    if (userModel == null) {
                      Utils.showToast(message: "User not found");
                      debugPrint(
                        "Sending user update with uId: ${userModel?.uId}",
                      );
                      return;
                    }
                    ;

                    FocusScope.of(context).unfocus();

                    final formattedText = Utils.capitalizeFirstLetter(
                      textEditingController.text,
                    );
                    context.read<UserBloc>().add(
                      UpdateUserEvent(
                        userModel: userModel.copyWith(userName: formattedText),
                      ),
                    );
                    Future.delayed(Duration(milliseconds: 100), () {
                      if (mounted) Navigator.pop(context);
                    });
                  },
                  isUpdateField: IsUpdateField.yes,
                  controller: textEditingController,
                ),
              );
            },
          ),
        );
      },
    );
  }

  showForEditDescription(BuildContext context, description) {
    final TextEditingController textEditingController = TextEditingController(
      text: description,
    );
    return showModalBottomSheet(
      isScrollControlled: true,
      enableDrag: true,
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              return SizedBox(
                height: 100,
                width: double.infinity,
                child: CustomTextFormField(
                  hintText: description == null ? "Add a description" : "",
                  onTap: () {
                    if (textEditingController.text.isEmpty) {
                      return;
                    } else if (textEditingController.text == description) {
                      Utils.showToast(message: "Nothing to Change");
                      Navigator.pop(context);
                      return;
                    }
                    final userModel = state is UserFetched
                        ? state.userModel
                        : null;

                    FocusScope.of(context).unfocus();
                    if (userModel != null) {
                      context.read<UserBloc>().add(
                        UpdateUserEvent(
                          userModel: userModel.copyWith(
                            description: textEditingController.text,
                          ),
                        ),
                      );
                    }
                    Navigator.pop(context);
                  },
                  isUpdateField: IsUpdateField.yes,
                  controller: textEditingController,
                ),
              );
            },
          ),
        );
      },
    );
  }

  uploadPicture(BuildContext context, imageFile) {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "Want to upload selected picture",
            style: context.bodyMedium!.copyWith(fontWeight: FontWeight.w700),
          ),
          actions: [
            GestureDetector(
              onTap: () {
                context.read<UserBloc>().add(ClearSelectedImageEvent());
                Navigator.of(context).pop();
              },
              child: Text(
                "No",
                style: context.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.redColor,
                  fontSize: 20,
                ),
              ),
            ),
            20.width,
            GestureDetector(
              onTap: () {
                context.read<UserBloc>().add(
                  UploadImageEvent(imageFile: imageFile),
                );
                Navigator.of(context).pop();
              },
              child: Text(
                "Yes",
                style: context.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.blueColor,
                  fontSize: 20,
                ),
              ),
            ),
            10.width,
          ],
        );
      },
    );
  }

  showPicture(BuildContext context, uid) {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      context.read<UserBloc>().add(
                        PickImageEvent(onCamera: true),
                      );
                      Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.camera_alt),
                  ),
                  Text(
                    "Camera",
                    style: context.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              40.width,
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      context.read<UserBloc>().add(
                        PickImageEvent(onCamera: false),
                      );
                      Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.picture_in_picture),
                  ),
                  Text(
                    "Gallery",
                    style: context.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
