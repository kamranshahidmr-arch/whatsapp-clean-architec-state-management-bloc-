import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shimmer/shimmer.dart';

class Utils {
  static void showToast({required String message, Color? color = Colors.red}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 0,
      backgroundColor: color,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  static RegExp getFormattedEmail() {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  }

  static RegExp getFormattedPhoneNumber() {
    return RegExp(r'^[0-9]{11}$');
  }

  static Future naviHelper(BuildContext context, Widget screen) async {
    return await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  static Future routineNaviHelper({
    required BuildContext context,
    required Route route,
  }) async {
    return await Navigator.push(
      context,
      route,
    );
  }

  static Future naviHelperReplace(BuildContext context, Widget screen) async {
    return await Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  static String capitalizeFirstLetter(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1);
  }

  static showLoader(BuildContext context) {
    context.loaderOverlay.show();
  }

  static hideLoader(BuildContext context) {
    context.loaderOverlay.hide();
  }

  static shimmerEffect(Widget child) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: child,
    );
  }

  static String getChatId(String uid1, String uid2) {
    if (uid1.compareTo(uid2) < 0) {
      return "${uid1}_$uid2";
    } else {
      return "${uid2}_$uid1";
    }
  }
}
