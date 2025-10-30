import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';

class AppLifecycleHandler with WidgetsBindingObserver {
  bool _wasPaused = false;

  AppLifecycleHandler() {
    WidgetsBinding.instance.addObserver(this);
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final dateTime = DateTime.now();

    switch (state) {
      case AppLifecycleState.resumed:
        if (_wasPaused && userId != null) {
          final isConnected =
              await NetWorkConfiguration.isConnectedToInternet();

          await NetWorkConfiguration.updateUserNetworkStatus(
            isOnline: isConnected,
            dateTime: dateTime,
          );
          _wasPaused = false;
        }
        break;

      case AppLifecycleState.paused:
        _wasPaused = true;
        if (userId != null) {
          await NetWorkConfiguration.updateUserNetworkStatus(
            isOnline: false,
            dateTime: dateTime,
          );
        }
        break;

      case AppLifecycleState.detached:
        if (userId != null) {
          await NetWorkConfiguration.updateUserNetworkStatus(
            isOnline: false,
            dateTime: dateTime,
          );
        }
        break;

      case AppLifecycleState.hidden:
        break;

      default:
        break;
    }
  }
}
