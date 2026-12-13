import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:ticked/constants/animations.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/controllers/calendar_controller.dart';
import 'package:ticked/models/task_model.dart';
import 'package:ticked/widgets/app_bar.dart';
import 'package:ticked/widgets/task_tiles.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final CalendarController controller = Get.put(CalendarController());

  Widget _navButton(
    IconData icon,
    VoidCallback onTap, {
    Offset iconOffset = Offset.zero,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: AppColors.paleLavender,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Transform.translate(
            offset: iconOffset,
            child: Icon(
              icon,
              color: AppColors.primaryPurple,
              size: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _dayCell(DateTime day, DateTime selected) {
    final isSelected =
        day.year == selected.year &&
        day.month == selected.month &&
        day.day == selected.day;
    final dots = controller.dotsForDay(day);

    return GestureDetector(
      onTap: () => controller.selectDay(day),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              DateFormat('EEE').format(day),
              style: GoogleFonts.figtree(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.whiteCards : AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                '${day.day}',
                style: GoogleFonts.figtree(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? AppColors.whiteCards
                      : AppColors.darkNavyText,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: dots.isNotEmpty
                  ? dots
                        .map(
                          (color) => Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.whiteCards : color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                        .toList()
                  : [
                      const SizedBox(
                        height: 5,
                        width: 5,
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekStripCard() {
    return Obx(() {
      final days = controller.weekDays;
      final selected = controller.selectedDate.value;
      // Access taskList so the Obx reacts to task changes (dots update).
      controller.taskController.taskList.length;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.whiteCards,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  controller.monthYearLabel,
                  style: GoogleFonts.figtree(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: AppColors.darkNavyText,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 8,
                  children: [
                    _navButton(
                      Icons.arrow_back_ios,
                      controller.goToPreviousWeek,
                      iconOffset: const Offset(2, 0),
                    ),
                    _navButton(
                      Icons.arrow_forward_ios,
                      controller.goToNextWeek,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: days.map((day) => _dayCell(day, selected)).toList(),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _selectedDayHeader() {
    return Obx(() {
      final tasks = controller.tasksForSelectedDate;
      final count = tasks.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.selectedDayLabel,
            style: GoogleFonts.figtree(
              fontWeight: FontWeight.w700,
              fontSize: 21,
              color: AppColors.darkNavyText,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$count ${count == 1 ? 'task' : 'tasks'}',
            style: GoogleFonts.figtree(
              fontWeight: FontWeight.w500,
              fontSize: 15,
              height: 1.25,
              color: AppColors.mutedText,
            ),
          ),
        ],
      );
    });
  }

  Widget _taskList() {
    return Obx(() {
      final tasks = controller.tasksForSelectedDate;

      if (tasks.isEmpty) {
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

      return ListView.builder(
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 22),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final Task task = tasks[index];
          return TaskTile(currentTask: task);
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 13),
        const MyAppBar(),
        const SizedBox(height: 16),
        _weekStripCard(),
        const SizedBox(height: 20),
        _selectedDayHeader(),
        const SizedBox(height: 10),
        Expanded(child: _taskList()),
      ],
    );
  }
}
