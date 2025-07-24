import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';
import 'package:whatsapp_bloc/views/auth_view/login/login_screen.dart';

import '../../../app_const/app_colors.dart';
import '../../../app_management/providers/text_form_field/text_form_field.dart';
import '../../../custom_widgets/custom_button.dart';
import '../../../custom_widgets/custom_text_form_field.dart';
import '../../../utils/Utils/utils.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _emailController.dispose();
    _confirmPasswordController.dispose();
    _userNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("SignUpScreen build called");
    return Scaffold(appBar: _getAppBar(context), body: _getBody(context));
  }

  PreferredSizeWidget _getAppBar(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: Text(
        "SignUp Screen",
        style: context.displayMedium!.copyWith(color: AppColors.blackColor),
      ),
    );
  }

  Widget _getBody(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        context.read<TextFormFieldProvider>().clearFields();
        return true;
      },
      child: BlocListener<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserLoadingState) {
            Utils.showLoader(context);
          } else if (state is UserSignedInState) {
            Utils.hideLoader(context);
            Utils.showToast(
              message: "User Created Successfully",
              color: AppColors.greenColor,
            );
            Utils.naviHelperReplace(context, LoginScreen());
            context.read<TextFormFieldProvider>().clearFields();
          } else if (state is UserErrorState) {
            Utils.hideLoader(context);
            Utils.showToast(message: state.errorMessage);
          }
        },
        child: Padding(
          padding: 20.paddingHorizontal,
          child: SingleChildScrollView(
            child: Column(
              spacing: 30,
              children: [
                20.height,
                CustomTextFormField(
                  onChanged: (value) =>
                      context.read<TextFormFieldProvider>().setEmail(value),
                  hintText: "Enter your email",
                  controller: _emailController,
                ),
                CustomTextFormField(
                  onChanged: (value) =>
                      context.read<TextFormFieldProvider>().setUserName(value),
                  controller: _userNameController,
                  hintText: "Enter your username",
                ),
                CustomTextFormField(
                  isNumberField: true,
                  onChanged: (value) => context
                      .read<TextFormFieldProvider>()
                      .setPhoneNumber(value),
                  controller: _phoneNumberController,
                  hintText: "Enter your phone  number",
                ),
                CustomTextFormField(
                  isPasswordField: true,
                  onEyeIcon: true,
                  onChanged: (value) =>
                      context.read<TextFormFieldProvider>().setPassword(value),
                  controller: _passwordController,
                  hintText: "Enter your password",
                ),
                CustomTextFormField(
                  isConfirmPasswordField: true,
                  onEyeIcon: true,
                  onChanged: (value) => context
                      .read<TextFormFieldProvider>()
                      .setConfirmPassword(value),
                  controller: _confirmPasswordController,
                  hintText: "Confirm your password",
                ),
                Consumer<TextFormFieldProvider>(
                  builder: (context, value, child) {
                    final watchField = context.watch<TextFormFieldProvider>();
                    final watchConnectivity = context
                        .watch<NetWorkConfiguration>();
                    return CustomButton(
                      isImage: true,
                      onTap: () async {
                        debugPrint("on Tap");
                        if (!watchConnectivity.isStreamOnline) {
                          Utils.showToast(message: "No Network Connection");
                        } else if (watchField.email!.isEmpty) {
                          Utils.showToast(message: "Please enter your email");
                          return;
                        } else if (watchField.userName.isEmpty) {
                          Utils.showToast(
                            message: "Please enter your username",
                          );
                          return;
                        } else if (watchField.phoneNumber.isEmpty) {
                          Utils.showToast(
                            message: "Please enter your phone number",
                          );
                          return;
                        } else if (!Utils.getFormattedPhoneNumber().hasMatch(
                          watchField.phoneNumber,
                        )) {
                          Utils.showToast(
                            message: "Enter a valid 11-digit phone number",
                          );
                          return;
                        } else if (watchField.password!.isEmpty) {
                          Utils.showToast(
                            message: "Please enter your password",
                          );
                          return;
                        } else if (!Utils.getFormattedEmail().hasMatch(
                          watchField.email ?? "",
                        )) {
                          Utils.showToast(message: "Wrong Email");
                          return;
                        } else if (await watchField.checkPasswordsMatch()) {
                          Utils.showToast(message: "Passwords do not match");
                          return;
                        } else if (await watchField.checkLength()) {
                          Utils.showToast(
                            color: AppColors.greenColor,
                            message:
                                "Passwords must be at least 6 characters long",
                          );
                          return;
                        }

                        context.read<UserBloc>().add(
                          CreateUserEvent(
                            phoneNumber: _phoneNumberController.text.trim(),
                            email: _emailController.text.trim(),
                            password: _passwordController.text.trim(),
                            userName: _userNameController.text.trim(),
                          ),
                        );
                      },
                      label: "Sign Up",
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
