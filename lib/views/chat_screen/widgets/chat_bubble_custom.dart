import 'package:chat_bubbles/bubbles/bubble_special_three.dart';
import 'package:flutter/material.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';

class ChatBubbleCustom extends StatelessWidget {
  final bool isSender;
  final bool isMessageGreen;
  final bool isSent;
  final bool isSeen;
  final bool isDelivered;
  final String message;
  final VoidCallback? onLongPress;
  final VoidCallback? onPress;

  const ChatBubbleCustom({
    super.key,
    required this.isSender,
    this.onLongPress,
    this.onPress,
    required this.message,
    this.isMessageGreen = false,
    this.isSent = false,
    this.isSeen = false,
    this.isDelivered = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onLongPress: onLongPress,
          onTap: onPress,
          child: Container(
            width: isMessageGreen ? double.infinity : null,
            color: isMessageGreen
                ? AppColors.greenColor.withValues(alpha: 0.4)
                : null,
            child: BubbleSpecialThree(
              sent: isSent,
              delivered: isDelivered,
              seen: isSeen,
              isSender: isSender,
              text: message,
              color: isSender
                  ? AppColors.chatBubbleColorGreen
                  : AppColors.whiteColor,
              tail: true,
              textStyle: TextStyle(color: AppColors.blackColor, fontSize: 16),
            ),
          ),
        ),
        15.height,
      ],
    );
  }
}
