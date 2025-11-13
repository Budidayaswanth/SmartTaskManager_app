import 'package:flutter/material.dart';

enum TaskStatus { todo, inProgress, done }

extension TaskStatusX on TaskStatus {
  String get apiValue {
    switch (this) {
      case TaskStatus.todo:
        return 'TODO';
      case TaskStatus.inProgress:
        return 'IN_PROGRESS';
      case TaskStatus.done:
        return 'DONE';
    }
  }

  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Completed';
    }
  }

  Color get accent {
    switch (this) {
      case TaskStatus.todo:
        return const Color(0xFF3A7AFE);
      case TaskStatus.inProgress:
        return const Color(0xFFFFA726);
      case TaskStatus.done:
        return const Color(0xFF26A69A);
    }
  }

  static TaskStatus fromApi(String? value, {required bool completedFallback}) {
    switch (value) {
      case 'TODO':
        return TaskStatus.todo;
      case 'IN_PROGRESS':
        return TaskStatus.inProgress;
      case 'DONE':
        return TaskStatus.done;
      default:
        return completedFallback ? TaskStatus.done : TaskStatus.todo;
    }
  }
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final DateTime? dueDate;
  final DateTime? createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.dueDate,
    this.createdAt,
  });

  bool get completed => status == TaskStatus.done;

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final completedValue = _readBool(json, const [
      'completed',
      'isCompleted',
      'done',
    ]);

    final status = TaskStatusX.fromApi(
      _readString(json, const ['status', 'state', 'taskStatus']).toUpperCase(),
      completedFallback: completedValue,
    );

    return TaskModel(
      id: _readString(json, const ['id', '_id', 'taskId']),
      title: _readString(json, const ['title', 'name']),
      description: _readString(json, const [
        'description',
        'details',
        'content',
      ]),
      status: status,
      dueDate: _parseDate(json['dueDate'] ?? json['due_date']),
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'status': status.apiValue,
    'completed': completed,
    'dueDate': dueDate?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
  };

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
      if (value != null) return value.toString();
    }
    return '';
  }

  static bool _readBool(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is bool) return value;
      if (value is String) {
        final normalized = value.toLowerCase();
        if (normalized == 'true' ||
            normalized == 'completed' ||
            normalized == 'complete' ||
            normalized == 'done') {
          return true;
        }
        if (normalized == 'false' ||
            normalized == 'pending' ||
            normalized == 'open' ||
            normalized == 'in_progress' ||
            normalized == 'in-progress') {
          return false;
        }
      }
      if (value is num) {
        return value != 0;
      }
    }
    return false;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
