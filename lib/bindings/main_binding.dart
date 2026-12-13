import 'package:get/get.dart';

import 'package:ticked/controllers/focus_controller.dart';
import 'package:ticked/controllers/main_controller.dart';
import 'package:ticked/controllers/profile_controller.dart';
import 'package:ticked/controllers/task_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainController>(() => MainController());
    Get.lazyPut<TaskController>(() => TaskController());
    Get.lazyPut<FocusController>(() => FocusController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
