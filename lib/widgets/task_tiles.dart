import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/constants/vectors.dart';
import 'package:ticked/controllers/task_controller.dart';
import 'package:ticked/models/task_model.dart';
import 'package:ticked/utils/date_time_utils.dart';
import 'package:ticked/widgets/category_pill.dart';

class TaskTile extends StatelessWidget {
  TaskTile({
    super.key,
    required this.currentTask,
  });
  final TaskController controller = Get.find<TaskController>();
  final Task currentTask;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      onDismissed: (direction) {
        controller.deleteTask(task: currentTask);
        print(direction);
      },

      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 8.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.red,
        ),
        // Background color when swiped
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete,
          color: AppColors.whiteCards,
          size: 25,
          fontWeight: FontWeight(500),
        ),
      ),
      key: ValueKey(currentTask.id),
      child: InkWell(
        focusColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onTap: () => controller.toggleTaskStatus(currentTask.id),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.whiteCards,
          ),
          padding: const EdgeInsetsGeometry.all(15),
          margin: const EdgeInsets.only(bottom: 8.5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 15,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: currentTask.isCompleted
                      ? AppColors.primaryPurple
                      : Colors.transparent,
                  border: BoxBorder.all(
                    width: currentTask.isCompleted ? 0 : 1,
                    color: AppColors.mutedText,
                  ),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Center(
                  child: Image.asset(
                    AppVectors.tick,
                    color: currentTask.isCompleted
                        ? AppColors.whiteCards
                        : Colors.transparent,
                    width: 19,
                    height: 19,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      currentTask.name,
                      style: GoogleFonts.figtree(
                        fontSize: 16,
                        fontWeight: const FontWeight(600),
                        color: currentTask.isCompleted
                            ? AppColors.mutedText
                            : AppColors.darkNavyText,

                        decoration: currentTask.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 16,
                          color: AppColors.mutedText,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          formatDateTimeIntoTime(currentTask.day),
                          style: GoogleFonts.figtree(
                            color: AppColors.mutedText,
                          ),
                        ),
                        const SizedBox(width: 18),
                        categoryPill(currentTask.category),
                      ],
                    ),
                  ],
                ),
              ),
              // TextButton(
              //   onPressed: () {},
              //   style: TextButton.styleFrom(
              //     padding: EdgeInsets.symmetric(horizontal: 0),

              //   ),
              //   child: Icon(
              //     Icons.more_vert,
              //     color: AppColors.mutedText,
              //     // size: 25,
              //     fontWeight: FontWeight(500),
              //   ),
              // ),
              PopupMenuButton<String>(
                color: AppColors.whiteCards,
                tooltip: 'Menu',
                onSelected: (value) => value == 'edit'
                    ? controller.openModalSheet(
                        forEdit: true,
                        taskId: currentTask.id,
                      )
                    : controller.deleteTask(task: currentTask),
                child: const Icon(
                  Icons.more_vert,
                  color: AppColors.mutedText,
                  size: 25,
                  fontWeight: FontWeight(500),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    height: 20,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(
                    color: AppColors.greyBorder,
                  ),
                  const PopupMenuItem(
                    height: 20,

                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red),
                        SizedBox(width: 10),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
