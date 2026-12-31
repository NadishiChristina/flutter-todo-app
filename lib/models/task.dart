import 'package:flutter/material.dart';

import 'priority.dart';

/// Everything about one task, in one object.
class Task {
  final String id;
  String title;
  bool isDone;
  Priority priority;
  DateTime? dueDate; // "?" means it can be null (no due date)

  Task({
    required this.id,
    required this.title,
    this.isDone = false,
    this.priority = Priority.medium,
    this.dueDate,
  });

  bool get isOverdue =>
      !isDone &&
      dueDate != null &&
      dueDate!.isBefore(DateUtils.dateOnly(DateTime.now()));

  // Object -> Map, so it can be turned into JSON text and saved.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
      };

  // Map -> Object, used when loading.
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        isDone: json['isDone'] as bool,
        priority: Priority.values.byName(json['priority'] as String),
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate'] as String),
      );
}
