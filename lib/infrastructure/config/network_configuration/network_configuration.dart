import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';

import '../../../app_management/bloc/user_bloc/user_bloc.dart';
import '../../../utils/Utils/utils.dart';

class NetWorkConfiguration extends ChangeNotifier {
  late bool isStreamOnline = true;

  static Future<bool> isConnectedToInternet() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) return false;

    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  Future checkConnectionRealTime() async {
    Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) async {
      bool actualConnection = await isConnectedToInternet();

      isStreamOnline = actualConnection;
      notifyListeners();
      // if (!actualConnection) {
      //   Utils.showToast(
      //     message: "No internet connection",
      //     color: AppColors.redColor,
      //   );
      // } else {
      //   Utils.showToast(message: "Back online", color: AppColors.greenColor);
      // }
    });
  }

 static void monitorNetwork(UserBloc userBloc) {
    Connectivity().onConnectivityChanged.listen((results) async {
      bool actualConnection =
          await NetWorkConfiguration.isConnectedToInternet();
      userBloc.add(NetworkChangedEvent(isOnline: actualConnection));
    });
  }
}
