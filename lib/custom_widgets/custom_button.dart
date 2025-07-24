import 'package:flutter/material.dart';
import 'package:whatsapp_bloc/utils/extensions/extensions.dart';

class CustomButton extends StatelessWidget {
  final String? label;
  final VoidCallback? onTap;
  final bool isImage;

  const CustomButton({super.key, this.label, this.onTap, this.isImage = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        iconAlignment: IconAlignment.end,
        icon: isImage ? Image.asset("assets/images/Icon.png", scale: 40) : null,
        onPressed: onTap,
        label: Text(label ?? "Click Me", style: context.displayMedium),
      ),
    );
  }
}
