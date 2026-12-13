import 'package:uuid/uuid.dart';

import 'package:ticked/utils/enum_utils.dart';

enum Category { work, health, personal, learning }

class Task {
  Task({
    required this.id,
    required this.name,
    this.notes,
    required this.day,
    required this.reminder,
    required this.category,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.create({
    required String name,
    required String? notes,
    required DateTime day,
    required bool reminder,
    required Category category,
  }) {
    final DateTime now = DateTime.now();
    return Task(
      id: const Uuid().v4(),
      name: name,
      notes: notes,
      day: day,
      reminder: reminder,
      category: category,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    final DateTime day = DateTime.parse(json['day'] as String);
    final DateTime createdAt = json['createdAt'] != null
        ? DateTime.parse(json['createdAt'] as String)
        : day;
    return Task(
      id: json['id'] as String? ?? const Uuid().v4(),
      name: json['name'] as String? ?? '',
      notes: json['notes'] as String?,
      day: day,
      reminder: json['reminder'] as bool? ?? false,
      category: categoryFromString(json['category'] as String?),
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: createdAt,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : createdAt,
    );
  }

  final String id;
  String name;
  String? notes;
  DateTime day;
  bool reminder;
  Category category;
  bool isCompleted;
  final DateTime createdAt;
  DateTime updatedAt;

  Task copyWith({
    String? name,
    String? notes,
    DateTime? day,
    bool? reminder,
    Category? category,
    bool? isCompleted,
    DateTime? updatedAt,
  }) => Task(
    id: id,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    day: day ?? this.day,
    reminder: reminder ?? this.reminder,
    category: category ?? this.category,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'notes': notes,
    'day': day.toIso8601String(),
    'reminder': reminder,
    'category': category.name,
    'isCompleted': isCompleted,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  @override
  bool operator ==(Object other) => other is Task && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
