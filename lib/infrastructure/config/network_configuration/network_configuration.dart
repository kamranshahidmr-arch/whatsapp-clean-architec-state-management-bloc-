import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';
import 'package:whatsapp_bloc/main.dart';

import '../../../app_management/bloc/one_to_one_chat/chat_bloc/chat_bloc.dart';
import '../../../app_management/bloc/user_bloc/user_bloc.dart';
import '../../../utils/Utils/utils.dart';
import '../../models/message_model/message_model.dart';
import '../../models/user_model/user_model.dart';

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

  void updateNetworkStatus(bool isOnline) {
    if (isStreamOnline != isOnline) {
      isStreamOnline = isOnline;
      notifyListeners();
    }
  }

  static void monitorNetwork(UserBloc userBloc, ChatBloc chatBloc) {
    Connectivity().onConnectivityChanged.listen((results) async {
      final actualConnection =
          await NetWorkConfiguration.isConnectedToInternet();
      final networkConfig = getIt.get<NetWorkConfiguration>();
      networkConfig.updateNetworkStatus(actualConnection);
      debugPrint("Changed variable ${networkConfig.isStreamOnline}");
      userBloc.add(NetworkChangedEvent(isOnline: actualConnection));
      await NetWorkConfiguration.updateUserNetworkStatus(
        isOnline: actualConnection,
      );
      if (actualConnection) {
        debugPrint("Device is online. Syncing data...");
        networkConfig.fetchUserData(userBloc);
        processPendingDeletes(chatBloc);
        processPendingMessages(chatBloc);
      }
    });
  }

  void fetchUserData(userBloc) async {
    final prefs = await SharedPreferences.getInstance();
    final pendingUpdate = prefs.getString('pendingUserUpdate');
    if (pendingUpdate != null) {
      final userMap = jsonDecode(pendingUpdate);
      final userModel = UserModel.fromJson(Map<String, dynamic>.from(userMap));
      debugPrint("Syncing offline update: ${userModel.userName}");
      userBloc.add(UpdateUserEvent(userModel: userModel));
      prefs.remove('pendingUserUpdate');
    }
  }

  static Future<void> processPendingDeletes(ChatBloc bloc) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'pendingDeletes_${bloc.chatId}${bloc.currentUserId}';
    final jsonList = prefs.getStringList(key);
    if (jsonList == null || jsonList.isEmpty) return;

    final messages = jsonList
        .map((e) => MessageModel.fromJson(jsonDecode(e)))
        .toList();
    debugPrint("Pending deleted messages from SharedPreferences:");
    for (var msg in messages) {
      debugPrint(
        "Message ID: ${msg.messageId}, Text: ${msg.message}, Sender: ${msg.senderId}, Receiver: ${msg.receiverId}",
      );
    }
    bloc.add(
      MessagesDeletedFromMeEvent(
        chatId: bloc.chatId,
        currentUserId: bloc.currentUserId,
        messages: messages,
      ),
    );

    prefs.remove(key);
  }

  static Future<void> processPendingMessages(ChatBloc bloc) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'pendingMessages_${bloc.chatId}_${bloc.currentUserId}';
    final jsonList = prefs.getStringList(key);

    if (jsonList == null || jsonList.isEmpty) return;

    final messages = jsonList
        .map((e) => MessageModel.fromJson(jsonDecode(e)))
        .toList();

    final updatedList = <String>[];

    for (var msg in messages) {
      if (!msg.sync) {
        final syncingMsg = msg.copyWith(sync: true);
        updatedList.add(jsonEncode(syncingMsg.toJson(syncingMsg.messageId)));

        await prefs.setStringList(key, updatedList);

        try {
          await bloc.chatServices.sendMessage(bloc.chatModel!, syncingMsg);
          debugPrint("Successfully synced message ${msg.messageId}");
        } catch (e) {
          debugPrint("Failed to sync message ${msg.messageId}: $e");
          final revertedMsg = msg.copyWith(sync: false);
          updatedList.add(
            jsonEncode(revertedMsg.toJson(revertedMsg.messageId)),
          );
        }
      } else {
        updatedList.add(jsonEncode(msg.toJson(msg.messageId)));
      }
    }

    if (updatedList.isNotEmpty &&
        updatedList.every(
          (j) => MessageModel.fromJson(jsonDecode(j)).sync == true,
        )) {
      await prefs.remove(key);
    } else {
      await prefs.setStringList(key, updatedList);
    }
  }

  static Future<void> updateUserNetworkStatus({
    required bool isOnline,
    DateTime? dateTime,
  }) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) return;

    final userServices = getIt.get<UserServices>();
    final userModel = await userServices.getUser(userId).first;

    final updatedUser = userModel.copyWith(
      isOnline: isOnline,
      lastOnline: dateTime,
    );

    await userServices.updateUser(updatedUser);

    debugPrint("🔥 Updated user $userId status: $isOnline");
  }
}
