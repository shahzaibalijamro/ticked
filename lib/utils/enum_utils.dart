import 'package:ticked/models/task_model.dart';

Category categoryFromString(String? value) {
  switch (value) {
    case 'work':
    case 'Category.work':
      return Category.work;
    case 'health':
    case 'Category.health':
      return Category.health;
    case 'personal':
    case 'Category.personal':
      return Category.personal;
    default:
      return Category.learning;
  }
}
