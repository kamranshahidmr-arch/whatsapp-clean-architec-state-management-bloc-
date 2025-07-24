import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:whatsapp_bloc/app_const/app_theme_data.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/app_management/providers/text_form_field/text_form_field.dart';
import 'package:whatsapp_bloc/firebase_options.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/infrastructure/services/auth_services/auth_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/image_picker_services/image_picker_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';
import 'package:whatsapp_bloc/utils/Utils/utils.dart';
import 'package:whatsapp_bloc/views/auth_view/login/login_screen.dart';
import 'package:get_it/get_it.dart';
import 'package:whatsapp_bloc/views/bottom_navi_bar/bottom_navi_bar.dart';

import 'app_const/app_colors.dart';
import 'infrastructure/services/hive_services/hive_services.dart';

final getIt = GetIt.instance;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final appDocDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocDir.path);

  await HiveServices.init();
  getSingletonClasses();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userData = HiveServices.containsKey(
      "userSession",
      Utils.userSessionBox,
    );
    // HiveServices.deleteData("userSession", Utils.userSessionBox);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => TextFormFieldProvider()),
        ChangeNotifierProvider(create: (context) => NetWorkConfiguration()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => UserBloc(
              imagePickerServices: getIt.get<ImagePickerServices>(),
              netWorkConfiguration: getIt.get<NetWorkConfiguration>(),
              userServices: getIt.get<UserServices>(),
              authServices: getIt.get<AuthServices>(),
            ),
          ),
        ],
        child: BlocListener<UserBloc, UserState>(
          listener: (context, state) {
            if (state is UserLoadingState) {
              Utils.showLoader(context);
            } else if (state is UserErrorState) {
              Utils.hideLoader(context);
              Utils.showToast(message: state.errorMessage);
            } else if (state is UserNetworkState) {
              Utils.hideLoader(context);
              Utils.showToast(
                message: state.networkStatus!,
                color: state.networkStatus == "Online"
                    ? AppColors.greenColor
                    : AppColors.redColor,
              );
            }
          },
          child: Builder(
            builder: (context) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final userBloc = context.read<UserBloc>();
                NetWorkConfiguration.monitorNetwork(userBloc);
              });
              return GlobalLoaderOverlay(
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: AppThemeData.themeData(),
                  home: userData ? BottomNaviBar() : LoginScreen(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

void getSingletonClasses() {
  getIt.registerSingleton<UserServices>((UserServices()));
  getIt.registerSingleton<AuthServices>((AuthServices()));
  getIt.registerSingleton<NetWorkConfiguration>((NetWorkConfiguration()));
  getIt.registerSingleton<ImagePickerServices>((ImagePickerServices()));
}
