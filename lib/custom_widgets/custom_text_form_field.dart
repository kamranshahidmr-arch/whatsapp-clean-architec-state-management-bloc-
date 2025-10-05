import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/app_management/providers/text_form_field/text_form_field.dart';
import 'package:whatsapp_bloc/utils/enums/enums.dart';

class CustomTextFormField extends StatelessWidget {
  final String? hintText;
  final FocusNode? focusNode;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onMsgSend;
  final VoidCallback? onDocumentSend;
  final bool onEyeIcon;
  final bool isPasswordField;
  final bool isConfirmPasswordField;
  final bool isNumberField;
  final bool isMsgSend;
  final IsUpdateField? isUpdateField;

  const CustomTextFormField({
    super.key,
    required this.controller,
    this.onEyeIcon = false,
    this.isMsgSend = false,
    this.onChanged,
    this.focusNode,
    this.onMsgSend,
    this.hintText,
    this.validator,
    this.isPasswordField = false,
    this.isConfirmPasswordField = false,
    this.isNumberField = false,
    this.isUpdateField = IsUpdateField.no,
    this.onTap,
    this.onDocumentSend,
  });

  @override
  Widget build(BuildContext context) {
    bool obscureText = true;
    final providerContextWatch = context.watch<TextFormFieldProvider>();
    final providerContextRead = context.read<TextFormFieldProvider>();
    if (isPasswordField) {
      obscureText = providerContextWatch.isObscurePassword;
    } else if (isConfirmPasswordField) {
      obscureText = providerContextWatch.isObscureConfirmPassword;
    } else {
      obscureText = false;
    }
    return isUpdateField == IsUpdateField.yes
        ? TextFormField(
            controller: controller,
            decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(),
              focusedBorder: UnderlineInputBorder(),
              suffixIcon: GestureDetector(
                onTap: onTap,
                child: Icon(Icons.done, color: AppColors.greenColor),
              ),
              hintText: hintText,
            ),
          )
        : isUpdateField == IsUpdateField.messageField
        ? TextFormField(
      focusNode: focusNode,
            onChanged: onChanged,
            controller: controller,
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(
                  color: AppColors.greyColor.withValues(alpha: 0.5),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(
                  color: AppColors.greyColor.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  isMsgSend ? Icons.send : Icons.file_copy_outlined,
                  color: AppColors.blueColor,
                ),
                onPressed: isMsgSend ? onMsgSend : onDocumentSend,
              ),
              hintText: hintText,
            ),
          )
        : Material(
            borderRadius: BorderRadius.circular(4),
            elevation: 2,
            color: Colors.white,
            child: TextFormField(
              inputFormatters: isNumberField
                  ? [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ]
                  : null,
              keyboardType: isNumberField ? TextInputType.phone : null,
              autofocus: false,
              obscureText: onEyeIcon ? obscureText : obscureText,
              onChanged: onChanged,
              validator: validator,
              controller: controller,
              decoration: InputDecoration(
                suffixIcon: onEyeIcon
                    ? IconButton(
                        onPressed: () {
                          if (isPasswordField) {
                            providerContextRead.togglePasswordObscure();
                          } else if (isConfirmPasswordField) {
                            providerContextRead.toggleConfirmPasswordObscure();
                          }
                        },
                        icon: Icon(
                          obscureText
                              ? Icons.remove_red_eye_outlined
                              : CupertinoIcons.eye_slash,
                        ),
                      )
                    : null,
                border: OutlineInputBorder(),
                errorBorder: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey.withValues(alpha: 0.2),
                enabledBorder: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(),
                hintText: hintText,
              ),
            ),
          );
  }
}
