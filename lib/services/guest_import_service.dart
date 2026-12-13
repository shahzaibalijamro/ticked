import 'dart:convert';

import 'package:ticked/constants/pref_keys.dart';
import 'package:ticked/controllers/utils_controller.dart';
import 'package:ticked/models/task_model.dart';
import 'package:ticked/services/task_repository.dart';

class GuestImportService {
  GuestImportService({required this.utils});

  final AppUtils utils;

  int get guestTaskCount =>
      utils.getStringList(key: AppPrefKeys.guestTasks).length;

  Future<void> importInto({required String uid}) async {
    final List<Task> tasks = utils
        .getStringList(key: AppPrefKeys.guestTasks)
        .map(
          (String encoded) =>
              Task.fromJson(jsonDecode(encoded) as Map<String, dynamic>),
        )
        .toList();
    if (tasks.isEmpty) {
      return;
    }

    final CloudTaskRepository repository = CloudTaskRepository(uid: uid);
    await repository.upsertAll(tasks);
    repository.dispose();
    await utils.storeStringListInPrefs(
      key: AppPrefKeys.guestTasks,
      value: <String>[],
    );
  }
}
