class TaskModel {
  final String id;
  final String title;
  final String description;
  final bool completed;
  final DateTime? dueDate;
  final DateTime? createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.completed,
    this.dueDate,
    this.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: _readString(json, const ['id', '_id', 'taskId']),
    title: _readString(json, const ['title', 'name']),
    description: _readString(json, const ['description', 'details', 'content']),
    completed: _readBool(json, const [
      'completed',
      'isCompleted',
      'done',
      'status',
    ]),
    dueDate: _parseDate(json['dueDate'] ?? json['due_date']),
    createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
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
