import 'dart:math';
import 'package:flutter/material.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';

class CustomSettingContainer extends StatelessWidget {
  final String? userName;
  final String? description;
  final String? imageUrl;
  final VoidCallback? onTap;

  const CustomSettingContainer({
    super.key,
    this.userName,
    this.onTap,
    this.description,
    this.imageUrl,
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
        : "?";
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return Container(
      height: 90,
      width: double.infinity,
      decoration: BoxDecoration(color: AppColors.whiteColor),
      child: Padding(
        padding: 20.paddingHorizontal + 10.paddingVertical,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              maxRadius: 30,
              backgroundColor: hasImage
                  ? Colors.transparent
                  : _generateColor(userName ?? ""),
              backgroundImage: hasImage ? NetworkImage(imageUrl!) : null,
              child: !hasImage
                  ? Text(
                      avatarInitial,
                      style: context.displaySmall!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            10.width,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  userName ?? "",
                  style: context.bodyMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  description ?? "",
                  style: context.bodyMedium!.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              onPressed: onTap,
              icon: const Icon(Icons.arrow_forward_ios, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
