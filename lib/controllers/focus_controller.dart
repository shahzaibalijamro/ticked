import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/controllers/task_controller.dart';
import 'package:ticked/models/task_model.dart';
import 'package:ticked/widgets/confirmation_dialog.dart';

class FocusController extends GetxController {
  static const List<int> durationOptions = [15, 25, 45];
  static const int defaultDurationMinutes = 25;

  final TaskController taskController = Get.find<TaskController>();

  final RxInt selectedDurationMinutes = defaultDurationMinutes.obs;
  final RxInt remainingSeconds = (defaultDurationMinutes * 60).obs;
  final RxBool isRunning = false.obs;
  final RxBool hasStarted = false.obs;
  final Rxn<Task> selectedTask = Rxn<Task>();

  Timer? _timer;
  Worker? _taskListWorker;

  List<Task> get incompleteTasks =>
      taskController.taskList.where((task) => !task.isCompleted).toList();

  int get totalSeconds => selectedDurationMinutes.value * 60;

  double get progress => totalSeconds == 0
      ? 1.0
      : (remainingSeconds.value / totalSeconds).clamp(0.0, 1.0);

  String get formattedTime {
    final int minutes = remainingSeconds.value ~/ 60;
    final int seconds = remainingSeconds.value % 60;
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  String get primaryButtonLabel {
    if (isRunning.value) return 'Pause focus';
    if (hasStarted.value) return 'Resume focus';
    return 'Start focus';
  }

  bool get canChangeSelection => !hasStarted.value;

  @override
  void onInit() {
    super.onInit();
    _syncSelectedTask();
    _taskListWorker = ever(
      taskController.taskList,
      (_) => _syncSelectedTask(),
    );
  }

  void _syncSelectedTask() {
    final Task? current = selectedTask.value;
    final Task? latest = current == null
        ? null
        : taskController.taskById(current.id);

    if (latest != null && !latest.isCompleted) {
      selectedTask.value = latest;
      return;
    }

    if (!hasStarted.value) {
      final List<Task> pending = incompleteTasks;
      selectedTask.value = pending.isNotEmpty ? pending.first : null;
    } else if (latest == null || latest.isCompleted) {
      selectedTask.value = null;
    }
  }

  void selectTask({required Task task}) {
    if (!canChangeSelection) return;
    selectedTask.value = task;
    Get.back();
  }

  void selectDuration({required int minutes}) {
    if (!canChangeSelection) return;
    selectedDurationMinutes.value = minutes;
    remainingSeconds.value = minutes * 60;
  }

  void toggleTimer() {
    if (isRunning.value) {
      pauseTimer();
    } else {
      startTimer();
    }
  }

  void startTimer() {
    if (isRunning.value) return;
    if (remainingSeconds.value <= 0) {
      remainingSeconds.value = totalSeconds;
    }
    hasStarted.value = true;
    isRunning.value = true;
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _onTick(),
    );
  }

  void pauseTimer() {
    _timer?.cancel();
    _timer = null;
    isRunning.value = false;
  }

  void resetTimer() {
    _timer?.cancel();
    _timer = null;
    isRunning.value = false;
    hasStarted.value = false;
    remainingSeconds.value = totalSeconds;
    _syncSelectedTask();
  }

  void _onTick() {
    if (remainingSeconds.value > 1) {
      remainingSeconds.value--;
    } else {
      remainingSeconds.value = 0;
      _completeSession();
    }
  }

  void _completeSession() {
    _timer?.cancel();
    _timer = null;
    isRunning.value = false;
    hasStarted.value = false;

    final Task? focusedTask = selectedTask.value;
    remainingSeconds.value = totalSeconds;

    if (focusedTask != null &&
        !focusedTask.isCompleted &&
        taskController.taskList.contains(focusedTask)) {
      _showCompletionDialog(focusedTask);
    } else {
      _showSnackbar(message: 'Focus session complete! Great work.');
      _syncSelectedTask();
    }
  }

  void completeFocusedTask({required Task task}) {
    final Task? latest = taskController.taskById(task.id);
    if (latest != null && !latest.isCompleted) {
      taskController.toggleTaskStatus(latest.id);
    }
    _syncSelectedTask();
    _showSnackbar(message: 'Task marked as completed!');
  }

  void openAddTaskFromEmptySheet() {
    Get.back();
    taskController.openModalSheet();
  }

  void _showCompletionDialog(Task task) async {
    final bool? shouldComplete = await Get.dialog<bool>(
      ConfirmationDialog(
        icon: Icons.check_rounded,
        iconColor: AppColors.primaryPurple,
        iconBackground: AppColors.paleLavender,
        title: 'Focus session complete!',
        message: 'Would you like to mark "${task.name}" as completed?',
        cancelLabel: 'Keep pending',
        confirmLabel: 'Complete',
        confirmColor: AppColors.primaryPurple,
        confirmTextColor: AppColors.whiteCards,
      ),
      barrierDismissible: true,
    );

    if (shouldComplete == true) {
      completeFocusedTask(task: task);
    } else {
      _syncSelectedTask();
    }
  }

  void _showSnackbar({required String message}) {
    Get.rawSnackbar(
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.primaryPurple,
      borderRadius: 12,
      messageText: Text(
        message,
        style: GoogleFonts.figtree(
          color: AppColors.whiteCards,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      barBlur: 50,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  void onClose() {
    _timer?.cancel();
    _taskListWorker?.dispose();
    super.onClose();
  }
}
