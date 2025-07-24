import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/app_management/providers/text_form_field/text_form_field.dart';
import 'package:whatsapp_bloc/custom_widgets/custom_button.dart';
import 'package:whatsapp_bloc/custom_widgets/custom_text_form_field.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';
import 'package:whatsapp_bloc/main.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';
import 'package:whatsapp_bloc/views/auth_view/sign_up/sign_up_screen.dart';
import 'package:whatsapp_bloc/views/bottom_navi_bar/bottom_navi_bar.dart';

import '../../../utils/Utils/utils.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<NetWorkConfiguration>().checkConnectionRealTime();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _getAppBar(context), body: _getBody(context));
  }

  PreferredSizeWidget _getAppBar(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: Text(
        "Login Screen",
        style: context.displayMedium!.copyWith(color: AppColors.blackColor),
      ),
    );
  }

  Widget _getBody(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserLoadingState) {
          Utils.showLoader(context);
        } else if (state is UserLoggedInState) {
          Utils.hideLoader(context);
          Utils.showToast(
            message: "Login successful",
            color: AppColors.greenColor,
          );
          Utils.naviHelper(context, BottomNaviBar());
          emailController.clear();
          passwordController.clear();
          context.read<TextFormFieldProvider>().clearFields();
        } else if (state is UserErrorState) {
          Utils.hideLoader(context);
          Utils.showToast(message: state.errorMessage);
        }
      },
      child: SafeArea(
        child: Padding(
          padding: 20.paddingHorizontal,
          child: Column(
            children: [
              30.height,
              Text("Welcome To Whatsapp!!", style: context.labelLarge),
              30.height,
              CustomTextFormField(
                onChanged: (value) =>
                    context.read<TextFormFieldProvider>().setEmail(value),
                controller: emailController,
                hintText: "Enter your email",
              ),
              30.height,
              CustomTextFormField(
                isPasswordField: true,
                onEyeIcon: true,
                onChanged: (value) =>
                    context.read<TextFormFieldProvider>().setPassword(value),
                controller: passwordController,
                hintText: "Enter your password",
              ),
              10.height,
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    "Forgot Password?",
                    style: context.displayMedium?.copyWith(
                      fontSize: 18,
                      color: AppColors.greenColor.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
              10.height,
              Consumer<TextFormFieldProvider>(
                builder: (context, value, child) {
                  final watchForm = context.watch<TextFormFieldProvider>();
                  final connectivityWatch = context
                      .watch<NetWorkConfiguration>();
                  return CustomButton(
                    isImage: true,
                    onTap: () async {
                      if (!connectivityWatch.isStreamOnline) {
                        Utils.showToast(
                          message: "No internet connection",
                          color: AppColors.redColor,
                        );
                        return;
                      } else if (watchForm.email!.isEmpty) {
                        Utils.showToast(message: "Please enter your email");
                        return;
                      } else if (watchForm.password!.isEmpty) {
                        Utils.showToast(message: "Please enter your password");
                        return;
                      } else if (watchForm.email!.isNotEmpty &&
                          !Utils.getFormattedEmail().hasMatch(
                            watchForm.email ?? "",
                          )) {
                        Utils.showToast(message: "Wrong Email");
                      } else {
                        context.read<UserBloc>().add(
                          SignInUserEvent(
                            email: emailController.text,
                            password: passwordController.text,
                          ),
                        );
                      }
                    },
                    label: "Login",
                  );
                },
              ),
              10.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account?",
                    style: context.displayMedium?.copyWith(
                      fontSize: 16,
                      color: AppColors.blackColor,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      emailController.clear();
                      passwordController.clear();
                      context.read<TextFormFieldProvider>().clearFields();

                      Utils.naviHelper(context, SignUpScreen());
                    },
                    child: Text(
                      "Sign Up",
                      style: context.displayMedium?.copyWith(
                        fontSize: 16,
                        color: AppColors.greenColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
