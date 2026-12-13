import 'package:flutter_test/flutter_test.dart';

import 'package:ticked/models/task_model.dart';
import 'package:ticked/utils/enum_utils.dart';

void main() {
  group('Task', () {
    test('create assigns an id and timestamps', () {
      final Task task = Task.create(
        name: 'Write tests',
        notes: null,
        day: DateTime(2026, 1, 15, 9, 30),
        reminder: true,
        category: Category.work,
      );

      expect(task.id, isNotEmpty);
      expect(task.createdAt, isNotNull);
      expect(task.updatedAt, isNotNull);
      expect(task.isCompleted, isFalse);
    });

    test('json round trip preserves every field', () {
      final Task task = Task.create(
        name: 'Write tests',
        notes: 'Cover the model',
        day: DateTime(2026, 1, 15, 9, 30),
        reminder: true,
        category: Category.health,
      ).copyWith(isCompleted: true);

      final Task restored = Task.fromJson(task.toJson());

      expect(restored.id, task.id);
      expect(restored.name, task.name);
      expect(restored.notes, task.notes);
      expect(restored.day, task.day);
      expect(restored.reminder, task.reminder);
      expect(restored.category, task.category);
      expect(restored.isCompleted, task.isCompleted);
      expect(restored.createdAt, task.createdAt);
      expect(restored.updatedAt, task.updatedAt);
    });

    test('parses legacy json without id or timestamps', () {
      final Task task = Task.fromJson(<String, dynamic>{
        'name': 'Legacy task',
        'notes': null,
        'day': DateTime(2025, 12, 1, 8).toString(),
        'reminder': false,
        'category': 'Category.personal',
        'isCompleted': true,
      });

      expect(task.id, isNotEmpty);
      expect(task.category, Category.personal);
      expect(task.isCompleted, isTrue);
      expect(task.createdAt, DateTime(2025, 12, 1, 8));
    });
  });

  group('categoryFromString', () {
    test('supports current and legacy formats', () {
      expect(categoryFromString('work'), Category.work);
      expect(categoryFromString('Category.health'), Category.health);
      expect(categoryFromString('learning'), Category.learning);
      expect(categoryFromString('unknown'), Category.learning);
      expect(categoryFromString(null), Category.learning);
    });
  });
}
