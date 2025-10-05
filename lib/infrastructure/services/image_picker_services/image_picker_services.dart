import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerServices {
  ImagePicker imagePicker = ImagePicker();

  Future<File?> pickImage({required bool onCamera}) async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: onCamera ? ImageSource.camera : ImageSource.gallery,
      );

      if (image == null) return null;
      return File(image.path);
    } on PlatformException catch (e) {
      debugPrint('Platform Exception: ${e.code} - ${e.message}');
      if (e.code == 'channel-error') {
        debugPrint('Channel communication error - try restarting the app');
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }
}
