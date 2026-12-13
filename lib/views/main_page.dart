import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/constants/firestore_paths.dart';
import 'package:ticked/controllers/focus_controller.dart';
import 'package:ticked/controllers/main_controller.dart';
import 'package:ticked/controllers/profile_controller.dart';
import 'package:ticked/controllers/task_controller.dart';
import 'package:ticked/widgets/custom_nav_bar.dart';

enum Screen { home, calendar, focus, profile }

class MainScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final MainController controller = Get.find<MainController>();
  final TaskController taskController = Get.find<TaskController>();
  final FocusController focusController = Get.find<FocusController>();
  final ProfileController profileController = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryPurple,
        shape: const CircleBorder(),
        onPressed: () async {
          taskController.openModalSheet();
        },
        child: const Icon(
          Icons.add,
          color: AppColors.whiteCards,
          size: 35,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Obx(() {
          final screens = controller.screens;
          final currentIndex = controller.currentScreenIndex.value;
          return screens[currentIndex];
        }),
      ),
      bottomNavigationBar: Obx(
        () => CustomNavBar(
          currentIndex: controller.currentScreenIndex.value,
          onTap: controller.switchScreens,
        ),
      ),
    );
  }
}
