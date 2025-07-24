import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class CloudinaryServices {
  static Future<String?> uploadImageToCloudinary(
      File imageFile,
      String? urPreset,
      ) async {
    const String cloudName = 'dy5y9sf9e';
    String uploadPreset = urPreset!;

    const String uploadUrl =
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

    try {
      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final response = await request.send();
      final responseBody = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(
          responseBody.body,
        );
        return responseData['secure_url'];
      } else {
        debugPrint(
          'Failed to upload image. Status Code: ${response.statusCode}',
        );
        debugPrint('Response Body: ${responseBody.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Error uploading image to Cloudinary: $e');
      return null;
    }
  }

  static Future<String?> uploadVideoToCloudinary(
      File videoFile,
      String? urPreset,
      ) async {
    const String cloudName = 'dy5y9sf9e';
    String uploadPreset = urPreset!;

    const String uploadUrl =
        'https://api.cloudinary.com/v1_1/$cloudName/video/upload';

    try {
      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          videoFile.path,
          contentType: MediaType('video', 'mp4'),
        ),
      );

      final response = await request.send();
      final responseBody = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(
          responseBody.body,
        );
        return responseData['secure_url'];
      } else {
        debugPrint(
          'Failed to upload video. Status Code: ${response.statusCode}',
        );
        debugPrint('Response Body: ${responseBody.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Error uploading video to Cloudinary: $e');
      return null;
    }
  }
}
