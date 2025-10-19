import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/app_const/app_strings.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/infrastructure/services/auth_services/auth_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/hive_services/hive_services.dart';
import 'package:whatsapp_bloc/main.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';
import 'package:whatsapp_bloc/views/auth_view/login/login_screen.dart';
import 'package:whatsapp_bloc/views/settings_screen/widgets/custom_setting_container.dart';

import '../../utils/Utils/utils.dart';
import 'edit_profile_screen/edit_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  final user = FirebaseAuth.instance.currentUser;
  late AnimationController _controller;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _controller.forward();
    Future.microtask(() {
      if (user != null) {
        context.read<UserBloc>().add(FetchUserEvent(uid: user!.uid));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _getAppBar(context), body: _getBody(context));
  }

  PreferredSizeWidget _getAppBar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: Text(
        "Settings",
        style: context.displayMedium!.copyWith(color: AppColors.blackColor),
      ),
      actions: [
        IconButton(
          onPressed: () {
            final dateTime = DateTime.now();
            getIt.get<AuthServices>().logOut();
            Utils.naviHelperReplace(context, LoginScreen());
            NetWorkConfiguration.updateUserNetworkStatus(
              isOnline: false,
              dateTime: dateTime,
            );
            HiveServices.deleteData<String>(
              "userSession",
              AppStrings.userSessionBox,
            );
          },
          icon: Icon(Icons.logout),
        ),
      ],
    );
  }

  Widget _getBody(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserLoadingState) {
          Utils.showLoader(context);
        } else if (state is UserFetched) {
          Utils.hideLoader(context);
        } else if (state is UserErrorState) {
          Utils.hideLoader(context);
          Utils.showToast(message: state.errorMessage);
        }
      },
      child: Column(
        children: [
          10.height,
          BlocBuilder<UserBloc, UserState>(
            buildWhen: (previous, current) => current is UserFetched,
            builder: (context, state) {
              final userModel = state is UserFetched ? state.userModel : null;
              final userName = userModel?.userName;
              final userDescription = userModel?.description;
              final userImage = userModel?.userImage;
              debugPrint("User Image: $userImage");
              return Column(
                children: [
                  CustomSettingContainer(
                        onTap: () {
                          if (_isExiting) return;

                          setState(() => _isExiting = true);
                          _controller.reverse().then((_) async {
                            await Utils.naviHelper(
                              context,
                              EditProfileScreen(),
                            );
                            setState(() => _isExiting = false);
                            _controller.forward();
                          });
                        },

                        imageUrl: userImage,
                        userName: userName,
                        description:
                            userDescription ?? 'No description available',
                      )
                      .animate(controller: _controller)
                      .fadeIn(duration: 500.ms)
                      .slideX(begin: -0.5),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Want to Login this account?"),
          content: Text("Want to Login this account?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Close"),
            ),
          ],
        );
      },
    );
  }
}
