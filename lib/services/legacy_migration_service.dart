import 'dart:convert';

import 'package:ticked/constants/pref_keys.dart';
import 'package:ticked/controllers/utils_controller.dart';
import 'package:ticked/models/task_model.dart';

class LegacyMigrationService {
  LegacyMigrationService({required this.utils});

  final AppUtils utils;

  int get legacyTaskCount {
    int count = 0;
    for (final String key in _legacyTaskKeys()) {
      count += utils.getStringList(key: key).length;
    }
    return count;
  }

  Future<void> migrateToGuest() async {
    final List<Task> merged = _guestTasks();
    final Set<String> signatures = merged.map(_signature).toSet();

    for (final String key in _legacyTaskKeys()) {
      for (final String encoded in utils.getStringList(key: key)) {
        final Task? task = _decodeTask(encoded);
        if (task == null) {
          continue;
        }
        if (signatures.add(_signature(task))) {
          merged.add(task);
        }
      }
    }

    merged.sort((Task first, Task second) {
      return first.day.compareTo(second.day);
    });

    await utils.storeStringListInPrefs(
      key: AppPrefKeys.guestTasks,
      value: merged
          .map((Task task) => jsonEncode(task.toJson()))
          .toList(),
    );

    await _migrateLegacySettings();

    for (final String key in _legacyTaskKeys()) {
      await utils.removeKeyFromPrefs(key: key);
    }
    await utils.removeKeyFromPrefs(key: AppPrefKeys.legacyUsers);
    await utils.removeKeyFromPrefs(key: AppPrefKeys.legacyUserSession);
  }

  List<String> _legacyTaskKeys() {
    return utils
        .getKeys()
        .where(
          (String key) =>
              key != AppPrefKeys.guestTasks &&
              key.endsWith(AppPrefKeys.legacyTaskSuffix),
        )
        .toList();
  }

  List<Task> _guestTasks() {
    return utils
        .getStringList(key: AppPrefKeys.guestTasks)
        .map(_decodeTask)
        .whereType<Task>()
        .toList();
  }

  Task? _decodeTask(String encoded) {
    try {
      return Task.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _migrateLegacySettings() async {
    final Set<String> keys = utils.getKeys();
    for (final String key in keys) {
      if (key.endsWith(AppPrefKeys.legacyRemindersSuffix)) {
        final bool? value = utils.getBoolFromPrefs(key: key);
        if (value != null &&
            utils.getBoolFromPrefs(
                  key: AppPrefKeys.guestRemindersEnabled,
                ) ==
                null) {
          await utils.storeBoolInPrefs(
            key: AppPrefKeys.guestRemindersEnabled,
            value: value,
          );
        }
      } else if (key.endsWith(AppPrefKeys.legacyReminderHourSuffix)) {
        final int? value = utils.getIntFromPrefs(key: key);
        if (value != null &&
            utils.getIntFromPrefs(
                  key: AppPrefKeys.guestDefaultReminderHour,
                ) ==
                null) {
          await utils.storeIntInPrefs(
            key: AppPrefKeys.guestDefaultReminderHour,
            value: value,
          );
        }
      } else if (key.endsWith(AppPrefKeys.legacyReminderMinuteSuffix)) {
        final int? value = utils.getIntFromPrefs(key: key);
        if (value != null &&
            utils.getIntFromPrefs(
                  key: AppPrefKeys.guestDefaultReminderMinute,
                ) ==
                null) {
          await utils.storeIntInPrefs(
            key: AppPrefKeys.guestDefaultReminderMinute,
            value: value,
          );
        }
      }
    }
  }

  String _signature(Task task) {
    return '${task.name}|${task.day.toIso8601String()}|${task.category.name}|${task.isCompleted}';
  }
}
