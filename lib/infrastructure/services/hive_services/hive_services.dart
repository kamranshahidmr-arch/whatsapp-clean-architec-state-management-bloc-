import 'package:hive/hive.dart';

import '../../../utils/Utils/utils.dart';

class HiveServices {
  static Future<void> init() async {
    await Hive.openBox(Utils.userSessionBox);
    await Hive.openBox(Utils.userDataBox);
  }

  static Future<void> putData(String key, dynamic value, String boxName) async {
    final box = Hive.box(boxName);
    await box.put(key, value);
  }

  static dynamic getData(String key, String boxName) {
    final box = Hive.box(boxName);
    return box.get(key);
  }

  static bool containsKey(String key, String boxName) {
    final box = Hive.box(boxName);
    return box.containsKey(key);
  }
  static Future<void> deleteData(String key, String boxName) async {
    final box = Hive.box(boxName);
    await box.delete(key);
  }
}
