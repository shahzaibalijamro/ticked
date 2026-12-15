import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:ticked/constants/animations.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/controllers/task_controller.dart';
import 'package:ticked/models/task_model.dart';
import 'package:ticked/widgets/task_tiles.dart';

class TasksSection extends StatelessWidget {
  TasksSection({
    super.key,
  });
  final TaskController controller = Get.find<TaskController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "My Tasks",
              style: GoogleFonts.figtree(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppColors.darkNavyText,
                height: 1.25,
              ),
            ),
            Row(
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    iconAlignment: IconAlignment.end,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                  ),
                  onPressed: () {},
                  label: Text(
                    "See all",
                    style: GoogleFonts.figtree(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryPurple,
                      fontSize: 16,
                    ),
                  ),
                  icon: const Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.primaryPurple,
                    size: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
        Obx(() {
          final taskList = controller.taskList;
          if (taskList.isEmpty) {
            return Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                Center(
                  child: Lottie.asset(
                    AppAnimations.nothingAnimation,
                    height: 200,
                  ),
                ),
                Center(
                  child: Text(
                    "No tasks yet",
                    style: GoogleFonts.figtree(
                      color: AppColors.mutedText,
                      fontSize: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            );
          }

          return Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              // padding: const EdgeInsets.only(bottom: 22),
              itemBuilder: (context, index) {
                final Task currentTask = taskList[index];
                return TaskTile(currentTask: currentTask);
              },
              itemCount: taskList.length,
            ),
          );
        }),
      ],
    );
  }
}
