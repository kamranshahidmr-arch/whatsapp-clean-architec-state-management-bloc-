import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';
import 'package:whatsapp_bloc/infrastructure/services/hive_services/hive_services.dart';
import 'package:whatsapp_bloc/views/chat_screen/chat_screen.dart';
import 'package:whatsapp_bloc/views/settings_screen/settings_screen.dart';
import 'package:whatsapp_bloc/views/status_screen/status_screen.dart';

import '../../generated/assets.dart';
import '../../infrastructure/config/network_configuration/network_configuration.dart';
import '../../utils/Utils/utils.dart';

class BottomNaviBar extends StatefulWidget {
  const BottomNaviBar({super.key});

  @override
  State<BottomNaviBar> createState() => _BottomNaviBarState();
}

class _BottomNaviBarState extends State<BottomNaviBar> {
  @override
  void initState() {
    super.initState();
    context.read<NetWorkConfiguration>().checkConnectionRealTime();
  }

  int currentIndex = 0;
  List<Widget> _pages = [
    StatusScreen(),
    ChatScreen(),
    ChatScreen(),
    ChatScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages.elementAt(currentIndex),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (value) {
          currentIndex = value;
          setState(() {});
        },
        destinations: [
          NavigationDestination(
            icon: Image.asset(Assets.imagesShape, scale: 4),
            label: "Status",
            selectedIcon: Image.asset(
              scale: 4,
              Assets.imagesShape,
              color: AppColors.blueColor,
            ),
          ),
          NavigationDestination(
            icon: Image.asset(Assets.imagesShape1, scale: 4),
            label: "Calls",
            selectedIcon: Image.asset(
              Assets.imagesShape1,
              scale: 4,
              color: AppColors.blueColor,
            ),
          ),
          NavigationDestination(
            icon: Image.asset(Assets.imagesShape2, scale: 4),
            label: "Camera",
            selectedIcon: Image.asset(
              Assets.imagesShape2,
              scale: 4,
              color: AppColors.blueColor,
            ),
          ),
          NavigationDestination(
            icon: Image.asset(Assets.imagesShape3, scale: 4),
            label: "Chats",
            selectedIcon: Image.asset(
              Assets.imagesShape3,
              scale: 4,
              color: AppColors.blueColor,
            ),
          ),
          NavigationDestination(
            icon: Image.asset(Assets.imagesShape4, scale: 4),
            label: "Settings",
            selectedIcon: Image.asset(
              Assets.imagesShape4,
              scale: 4,
              color: AppColors.blueColor,
            ),
          ),
        ],
      ),
    );
  }
}
