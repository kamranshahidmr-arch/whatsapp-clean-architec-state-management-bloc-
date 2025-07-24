import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:whatsapp_bloc/utils/enums/enums.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';

import '../../../../app_const/app_colors.dart';

class CustomEditProfileContainer extends StatelessWidget {
  final String? userName;
  final String? imageUrl;
  final String? phoneNumber;
  final String? description;
  final bool isLocalImage;
  final String? localImagePath;
  final VoidCallback? onEditPressed;
  final VoidCallback? onTap;
  final EditProfileType? editProfileType;

  const CustomEditProfileContainer({
    super.key,
    this.userName,
    this.imageUrl,
    this.onEditPressed,
    this.onTap,
    this.editProfileType = EditProfileType.onProfile,
    this.phoneNumber,
    this.description,
    this.isLocalImage = false,
    this.localImagePath,
  });

  Color _generateColor(String input) {
    final random = Random(input.hashCode);
    return Color.fromARGB(
      255,
      100 + random.nextInt(155),
      100 + random.nextInt(155),
      100 + random.nextInt(155),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarInitial = (userName?.isNotEmpty ?? false)
        ? userName![0].toUpperCase()
        : "";
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    return editProfileType == EditProfileType.onProfile
        ? Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(color: AppColors.whiteColor),
            child: Padding(
              padding: 30.paddingLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  15.height,
                  Row(
                    children: [
                      CircleAvatar(
                        maxRadius: 40,
                        backgroundColor: hasImage
                            ? Colors.transparent
                            : _generateColor(userName ?? ""),
                        backgroundImage: isLocalImage
                            ? FileImage(File(localImagePath!))
                            : hasImage
                            ? NetworkImage(imageUrl!)
                            : null,
                        child: !hasImage
                            ? localImagePath != null
                                  ? SizedBox.shrink()
                                  : Text(
                                      avatarInitial,
                                      style: context.displaySmall!.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                            : null,
                      ),
                      15.width,
                      Text(
                        "Enter your name and add an optional\nprofile picture",
                      ),
                    ],
                  ),
                  10.height,
                  Padding(
                    padding: 20.paddingLeft,
                    child: GestureDetector(
                      onTap: onTap,
                      child: Text(
                        "Edit",
                        style: context.bodyMedium!.copyWith(
                          color: AppColors.blueColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  10.height,
                  Divider(),
                  Padding(
                    padding: 10.paddingRight,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          userName ?? "",
                          style: context.bodyMedium!.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: onEditPressed,
                          child: Icon(Icons.edit),
                        ),
                      ],
                    ),
                  ),
                  Divider(),
                ],
              ),
            ),
          )
        : editProfileType == EditProfileType.onPhoneNumber
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: 20.paddingLeft,
                child: Text(
                  "Phone Number",
                  style: context.bodyMedium!.copyWith(
                    color: AppColors.blackColor.withValues(alpha: 0.6),
                  ),
                ),
              ),
              5.height,
              Container(
                height: 50,
                width: double.infinity,
                color: AppColors.whiteColor,
                child: Padding(
                  padding: 15.paddingTop + 20.paddingLeft,
                  child: Text(
                    phoneNumber ?? "",
                    style: context.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          )
        : editProfileType == EditProfileType.onDescription
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: 20.paddingLeft,
                child: Text(
                  "Description",
                  style: context.bodyMedium!.copyWith(
                    color: AppColors.blackColor.withValues(alpha: 0.6),
                  ),
                ),
              ),
              5.height,
              Container(
                height: 50,
                width: double.infinity,
                color: AppColors.whiteColor,
                child: Padding(
                  padding: 20.paddingHorizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        description ?? "No description available",
                        style: context.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(onPressed: onTap, icon: Icon(Icons.edit)),
                    ],
                  ),
                ),
              ),
            ],
          )
        : SizedBox.shrink();
  }
}
