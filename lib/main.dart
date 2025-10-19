import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whatsapp_bloc/app_const/app_theme_data.dart';
import 'package:whatsapp_bloc/app_management/bloc/user_bloc/user_bloc.dart';
import 'package:whatsapp_bloc/app_management/providers/text_form_field/text_form_field.dart';
import 'package:whatsapp_bloc/firebase_options.dart';
import 'package:whatsapp_bloc/infrastructure/config/network_configuration/network_configuration.dart';
import 'package:whatsapp_bloc/infrastructure/services/auth_services/auth_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/chat_services/chat_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/image_picker_services/image_picker_services.dart';
import 'package:whatsapp_bloc/infrastructure/services/user_services/user_services.dart';
import 'package:whatsapp_bloc/views/auth_view/login/login_screen.dart';
import 'package:get_it/get_it.dart';
import 'package:whatsapp_bloc/views/bottom_navi_bar/bottom_navi_bar.dart';
import 'app_const/app_strings.dart';
import 'app_management/bloc/one_to_one_chat/chat_bloc/chat_bloc.dart';
import 'app_management/bloc/one_to_one_chat/cubits/chat/add_message_list/add_message_list_cubit.dart';
import 'app_management/bloc/one_to_one_chat/cubits/chat/get_typing_status/get_typing_status_cubit.dart';
import 'infrastructure/config/life_cycle/app_life_cycle.dart';
import 'infrastructure/models/chat_model/chat_model.dart';
import 'infrastructure/models/message_model/message_model.dart';
import 'infrastructure/models/user_model/user_model.dart';
import 'infrastructure/services/hive_services/hive_services.dart';

final getIt = GetIt.instance;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final appDocDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocDir.path);

  registerAdapters();
  await HiveServices.init();
  getSingletonClasses();
  getReFactoryClasses();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppLifecycleHandler lifecycleHandler;

  @override
  void initState() {
    super.initState();
    lifecycleHandler = AppLifecycleHandler();
  }

  @override
  void dispose() {
    super.dispose();
    lifecycleHandler.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userData = HiveServices.containsKey<String>(
      "userSession",
      AppStrings.userSessionBox,
    );

    // HiveServices.deleteData("userSession", Utils.userSessionBox);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => TextFormFieldProvider()),
        ChangeNotifierProvider(create: (context) => NetWorkConfiguration()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<UserBloc>()),
          BlocProvider(create: (context) => getIt<ChatBloc>()),
          BlocProvider(create: (context) => getIt<AddMessageListCubit>()),
          BlocProvider(create: (context) => getIt<GetTypingStatusCubit>()),
        ],
        child: Builder(
          builder: (context) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              final prefs = await SharedPreferences.getInstance();
              final chatId = prefs.getString('lastChatId') ?? '';
              final currentUserId = prefs.getString('lastUserId') ?? '';
              final receiverId = prefs.getString('receiverId') ?? '';
              final lastMessage = prefs.getString('lastMessage') ?? '';
              final userBloc = context.read<UserBloc>();
              final chatBloc = context.read<ChatBloc>();
              chatBloc.add(
                TakeChatAndUserId(
                  lastMessage: lastMessage,
                  chatId: chatId,
                  userId: currentUserId,
                  receiverId: receiverId,
                ),
              );
              NetWorkConfiguration.monitorNetwork(userBloc, chatBloc);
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
    );
  }
}

void getSingletonClasses() {
  getIt.registerSingleton<UserServices>((UserServices()));
  getIt.registerSingleton<AuthServices>((AuthServices()));
  getIt.registerSingleton<NetWorkConfiguration>((NetWorkConfiguration()));
  getIt.registerSingleton<ImagePickerServices>((ImagePickerServices()));
  getIt.registerSingleton<ChatServices>((ChatServices()));
}

void getReFactoryClasses() {
  getIt.registerFactory<UserBloc>(
    () => UserBloc(
      userServices: getIt<UserServices>(),
      authServices: getIt<AuthServices>(),
      imagePickerServices: getIt<ImagePickerServices>(),
      netWorkConfiguration: getIt<NetWorkConfiguration>(),
    ),
  );
  getIt.registerFactory(
    () => ChatBloc(
      typingCubit: getIt<GetTypingStatusCubit>(),
      chatServices: getIt<ChatServices>(),
      netWorkConfiguration: getIt<NetWorkConfiguration>(),
    ),
  );
  getIt.registerFactory(() => AddMessageListCubit());
  getIt.registerFactory(
    () => GetTypingStatusCubit(
      chatServices: getIt.get<ChatServices>(),
      userServices: getIt.get<UserServices>(),
    ),
  );
}

void registerAdapters() {
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(ChatModelAdapter());
  Hive.registerAdapter(MessageModelAdapter());
}
