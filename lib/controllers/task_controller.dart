import 'dart:async';

import 'package:flutter/material.dart'
    show
        Container,
        EdgeInsets,
        ElevatedButton,
        FontWeight,
        InkWell,
        Text,
        TimeOfDay;
import 'package:flutter/src/widgets/basic.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ticked/constants/colors.dart';
import 'package:ticked/controllers/auth_controller.dart';
import 'package:ticked/controllers/utils_controller.dart';
import 'package:ticked/models/task_model.dart';
import 'package:ticked/models/user_model.dart';
import 'package:ticked/services/task_repository.dart';
import 'package:ticked/widgets/bottom_add_task_sheet.dart';
import 'package:ticked/widgets/bottom_edit_task_sheet.dart';

class TaskController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  final RxList<Task> taskList = <Task>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString selectedTaskId = RxnString();

  TaskRepository? _repository;
  StreamSubscription<List<Task>>? _tasksSubscription;

  Task? get selectedTask {
    final String? id = selectedTaskId.value;
    if (id == null) {
      return null;
    }
    return taskById(id);
  }

  Task? taskById(String id) {
    for (final Task task in taskList) {
      if (task.id == id) {
        return task;
      }
    }
    return null;
  }

  int get totalTasks => taskList.length;

  int get completedTasks =>
      taskList.where((Task element) => element.isCompleted).length;

  double get progress => totalTasks == 0 ? 0 : completedTasks / totalTasks;

  @override
  void onInit() {
    super.onInit();
    _loadTasks();
  }

  void _loadTasks() {
    final bool isGuest = authController.isGuest.value;
    final User? currentUser = authController.user.value;
    if (!isGuest && currentUser == null) {
      isLoading.value = false;
      return;
    }

    _repository = isGuest
        ? GuestTaskRepository(utils: Get.find<AppUtils>())
        : CloudTaskRepository(uid: currentUser!.uid);

    _tasksSubscription = _repository!.watchTasks().listen(
      (List<Task> tasks) {
        taskList.assignAll(tasks);
        isLoading.value = false;
      },
      onError: (Object error) {
        isLoading.value = false;
        _showErrorSnackbar('Could not load your tasks.');
      },
    );
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  void addNewTask({
    required String name,
    required String notes,
    required DateTime selectedDate,
    required TimeOfDay selectedTime,
    required bool reminder,
    required Category category,
  }) async {
    if (name.trim().isEmpty) {
      return;
    }

    final Task task = Task.create(
      name: name.trim(),
      notes: notes.trim().isEmpty ? null : notes.trim(),
      day: _combineDateAndTime(selectedDate, selectedTime),
      reminder: reminder,
      category: category,
    );

    taskList.add(task);
    Get.back();
    await _repository?.upsertTask(task);
  }

  void deleteTask({
    required Task task,
  }) async {
    final int taskIndex = taskList.indexOf(task);

    if (taskIndex == -1) return;

    final Duration undoDuration = const Duration(seconds: 5);

    taskList.removeAt(taskIndex);

    final Completer<bool> completer = Completer<bool>();

    final Timer timer = Timer(
      undoDuration,
      () {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
        print(completer.isCompleted);
      },
    );

    Get.rawSnackbar(
      snackPosition: SnackPosition.BOTTOM,
      duration: undoDuration,
      backgroundColor: AppColors.errorBg,
      borderRadius: 12,
      messageText: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Task Deleted!',
            style: GoogleFonts.figtree(
              color: AppColors.errorText,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          InkWell(
            onTap: () {
              if (!completer.isCompleted) {
                timer.cancel();
                completer.complete(true);
                Get.closeCurrentSnackbar();
              }
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.errorText,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Undo?',
                style: GoogleFonts.figtree(
                  color: AppColors.whiteCards,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),

      barBlur: 50,

      margin: const EdgeInsets.all(12),
    );
    final shouldUndo = await completer.future;
    if (shouldUndo) {
      taskList.insert(taskIndex, task);
      return;
    }

    await _repository?.deleteTask(task.id);
  }

  void editTask({
    required String name,
    required String notes,
    required DateTime selectedDate,
    required TimeOfDay selectedTime,
    required bool reminder,
    required Category category,
  }) async {
    final Task? task = selectedTask;
    if (name.trim().isEmpty || task == null) {
      return;
    }

    final Task updatedTask = Task(
      id: task.id,
      name: name.trim(),
      notes: notes.trim().isEmpty ? null : notes.trim(),
      day: _combineDateAndTime(selectedDate, selectedTime),
      reminder: reminder,
      category: category,
      isCompleted: task.isCompleted,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );

    final int index = taskList.indexWhere((Task item) => item.id == task.id);
    if (index != -1) {
      taskList[index] = updatedTask;
    }
    Get.back();
    await _repository?.upsertTask(updatedTask);
  }

  void toggleTaskStatus(String id) async {
    final int index = taskList.indexWhere((Task item) => item.id == id);
    if (index == -1) {
      return;
    }

    final Task updatedTask = taskList[index].copyWith(
      isCompleted: !taskList[index].isCompleted,
      updatedAt: DateTime.now(),
    );
    taskList[index] = updatedTask;
    await _repository?.upsertTask(updatedTask);
  }

  void openModalSheet({bool forEdit = false, String? taskId}) {
    if (forEdit) {
      selectedTaskId.value = taskId;
    }
    Get.bottomSheet(
      forEdit ? const EditTaskSheet() : const AddTaskSheet(),
      isScrollControlled: true,
      ignoreSafeArea: false,
      isDismissible: false,
    );
  }

  @override
  void onClose() {
    _tasksSubscription?.cancel();
    _repository?.dispose();
    super.onClose();
  }

  void _showErrorSnackbar(String message) {
    Get.rawSnackbar(
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.errorBg,
      borderRadius: 12,
      messageText: Text(
        message,
        style: GoogleFonts.figtree(
          color: AppColors.errorText,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      barBlur: 50,
      margin: const EdgeInsets.all(12),
    );
  }
}
