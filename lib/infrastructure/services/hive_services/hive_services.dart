import 'package:hive/hive.dart';
import 'package:whatsapp_bloc/app_const/app_strings.dart';
import 'package:whatsapp_bloc/infrastructure/models/user_model/user_model.dart';


class HiveServices {
  static Future<void> init() async {
    await Hive.openBox<String>(AppStrings.userSessionBox);
    await Hive.openBox<UserModel>(AppStrings.userDataBox);
    await Hive.openBox<dynamic>(AppStrings.getUsersBox);
    // await Hive.deleteBoxFromDisk(AppStrings.userSessionBox);
    // await Hive.deleteBoxFromDisk(AppStrings.userDataBox);
    // await Hive.deleteBoxFromDisk(AppStrings.getUsersBox);
  }

  static Future<void> putData<T>(String key, T value, String boxName) async {
    final box = Hive.box<T>(boxName);
    await box.put(key, value);
  }

  static T? getData<T>(String key, String boxName) {
    final box = Hive.box<T>(boxName);
    return box.get(key);
  }


  static bool containsKey<T>(String key, String boxName) {
    final box = Hive.box<T>(boxName);
    return box.containsKey(key);
  }
  static Future<void> deleteData<T>(String key, String boxName) async {
    final box = Hive.box<T>(boxName);
    await box.delete(key);
  }
}
