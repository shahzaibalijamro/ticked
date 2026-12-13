import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ticked/constants/firestore_paths.dart';
import 'package:ticked/constants/pref_keys.dart';
import 'package:ticked/controllers/utils_controller.dart';
import 'package:ticked/models/task_model.dart';
import 'package:ticked/utils/enum_utils.dart';

abstract class TaskRepository {
  Stream<List<Task>> watchTasks();

  Future<void> upsertTask(Task task);

  Future<void> deleteTask(String id);

  Future<void> upsertAll(List<Task> tasks);

  Future<void> clear();

  void dispose();
}

class GuestTaskRepository implements TaskRepository {
  GuestTaskRepository({required this.utils});

  final AppUtils utils;
  final StreamController<List<Task>> _tasksController =
      StreamController<List<Task>>.broadcast();

  @override
  Stream<List<Task>> watchTasks() async* {
    yield _readTasks();
    yield* _tasksController.stream;
  }

  @override
  Future<void> upsertTask(Task task) async {
    final List<Task> tasks = _readTasks();
    final int index = tasks.indexWhere((Task item) => item.id == task.id);
    if (index == -1) {
      tasks.add(task);
    } else {
      tasks[index] = task;
    }
    await _writeTasks(tasks);
  }

  @override
  Future<void> deleteTask(String id) async {
    final List<Task> tasks = _readTasks();
    tasks.removeWhere((Task task) => task.id == id);
    await _writeTasks(tasks);
  }

  @override
  Future<void> upsertAll(List<Task> tasks) async {
    final List<Task> merged = _readTasks();
    for (final Task task in tasks) {
      final int index = merged.indexWhere((Task item) => item.id == task.id);
      if (index == -1) {
        merged.add(task);
      } else {
        merged[index] = task;
      }
    }
    await _writeTasks(merged);
  }

  @override
  Future<void> clear() => _writeTasks(<Task>[]);

  @override
  void dispose() {
    _tasksController.close();
  }

  List<Task> _readTasks() {
    return utils
        .getStringList(key: AppPrefKeys.guestTasks)
        .map(
          (String encoded) =>
              Task.fromJson(jsonDecode(encoded) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> _writeTasks(List<Task> tasks) async {
    await utils.storeStringListInPrefs(
      key: AppPrefKeys.guestTasks,
      value: tasks
          .map((Task task) => jsonEncode(task.toJson()))
          .toList(),
    );
    if (!_tasksController.isClosed) {
      _tasksController.add(tasks);
    }
  }
}

class CloudTaskRepository implements TaskRepository {
  CloudTaskRepository({required this.uid});

  final String uid;

  CollectionReference<Map<String, dynamic>> get _tasksCollection =>
      FirebaseFirestore.instance
          .collection(AppFirestorePaths.users)
          .doc(uid)
          .collection(AppFirestorePaths.tasks);

  @override
  Stream<List<Task>> watchTasks() {
    return _tasksCollection.snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) {
        final List<Task> tasks = snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> document) =>
                  _taskFromDocument(document.id, document.data()),
            )
            .toList();
        tasks.sort((Task first, Task second) {
          return first.createdAt.compareTo(second.createdAt);
        });
        return tasks;
      },
    );
  }

  @override
  Future<void> upsertTask(Task task) {
    return _tasksCollection
        .doc(task.id)
        .set(_taskToMap(task), SetOptions(merge: true));
  }

  @override
  Future<void> deleteTask(String id) {
    return _tasksCollection.doc(id).delete();
  }

  @override
  Future<void> upsertAll(List<Task> tasks) async {
    if (tasks.isEmpty) {
      return;
    }
    final WriteBatch batch = FirebaseFirestore.instance.batch();
    for (final Task task in tasks) {
      batch.set(_tasksCollection.doc(task.id), _taskToMap(task));
    }
    await batch.commit();
  }

  @override
  Future<void> clear() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _tasksCollection.get();
    if (snapshot.docs.isEmpty) {
      return;
    }
    final WriteBatch batch = FirebaseFirestore.instance.batch();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> document
        in snapshot.docs) {
      batch.delete(document.reference);
    }
    await batch.commit();
  }

  @override
  void dispose() {}

  Map<String, dynamic> _taskToMap(Task task) => {
    'name': task.name,
    'notes': task.notes,
    'day': task.day.toIso8601String(),
    'reminder': task.reminder,
    'category': task.category.name,
    'isCompleted': task.isCompleted,
    'createdAt': Timestamp.fromDate(task.createdAt),
    'updatedAt': Timestamp.fromDate(task.updatedAt),
  };

  Task _taskFromDocument(String id, Map<String, dynamic> data) {
    final DateTime now = DateTime.now();
    final Object? dayValue = data['day'];
    final Object? createdAtValue = data['createdAt'];
    final Object? updatedAtValue = data['updatedAt'];
    final DateTime day = dayValue is String
        ? DateTime.parse(dayValue)
        : dayValue is Timestamp
        ? dayValue.toDate()
        : now;
    return Task(
      id: id,
      name: data['name'] as String? ?? '',
      notes: data['notes'] as String?,
      day: day,
      reminder: data['reminder'] as bool? ?? false,
      category: categoryFromString(data['category'] as String?),
      isCompleted: data['isCompleted'] as bool? ?? false,
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : now,
      updatedAt: updatedAtValue is Timestamp ? updatedAtValue.toDate() : now,
    );
  }
}
