import 'package:dio/dio.dart';
import 'package:smarttask_app/constants/api.dart';
import 'package:smarttask_app/core/network/dio_client.dart';
import 'package:smarttask_app/model/task_model.dart';

/// WHY:
/// Handles all /api/tasks endpoints with consistent naming.
class TaskRepository {
  final Dio _dio = DioClient.create();

  /// Get all tasks
  Future<List<TaskModel>> getTasks({TaskStatus? status}) async {
    final res = await _dio.get(
      ApiConfig.tasks,
      queryParameters: status != null ? {'status': status.apiValue} : null,
    );
    final list = _extractListPayload(res.data);
    return list.map((item) => TaskModel.fromJson(_ensureMap(item))).toList();
  }

  /// Create a new task
  Future<TaskModel> createTask(
    String title, {
    String? description,
    TaskStatus status = TaskStatus.todo,
  }) async {
    final res = await _dio.post(
      ApiConfig.tasks,
      data: {
        'title': title,
        'description': description ?? '',
        'status': status.apiValue,
        'completed': status == TaskStatus.done,
      },
    );
    final map = _extractMapPayload(res.data);
    return TaskModel.fromJson(map);
  }

  /// Update an existing task
  Future<TaskModel> updateTask(String id, Map<String, dynamic> updates) async {
    final payload = Map<String, dynamic>.from(updates);
    if (payload['status'] is TaskStatus) {
      final status = payload.remove('status') as TaskStatus;
      payload['status'] = status.apiValue;
      payload['completed'] = status == TaskStatus.done;
    }
    final res = await _dio.put('${ApiConfig.tasks}/$id', data: payload);
    final map = _extractMapPayload(res.data);
    return TaskModel.fromJson(map);
  }

  /// Delete task by ID
  Future<void> deleteTask(String id) async {
    await _dio.delete('${ApiConfig.tasks}/$id');
  }

  List<dynamic> _extractListPayload(dynamic data) {
    final payload = _extractPayload(data);
    if (payload is List) return payload;

    if (payload is Map<String, dynamic>) {
      for (final key in ['items', 'content', 'tasks', 'data']) {
        final value = payload[key];
        if (value is List) return value;
      }
    }

    throw const FormatException(
      'Tasks response does not contain a list payload',
    );
  }

  Map<String, dynamic> _extractMapPayload(dynamic data) {
    final payload = _extractPayload(data);
    if (payload is Map<String, dynamic>) return payload;
    if (payload is List && payload.isNotEmpty) {
      return _ensureMap(payload.first);
    }

    throw const FormatException(
      'Task response does not contain an object payload',
    );
  }

  dynamic _extractPayload(dynamic data) {
    if (data is Map<String, dynamic>) {
      for (final key in [
        'data',
        'result',
        'payload',
        'response',
        'task',
        'tasks',
      ]) {
        if (data.containsKey(key) && data[key] != null) {
          return data[key];
        }
      }
    }
    return data;
  }

  Map<String, dynamic> _ensureMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const FormatException('Expected a JSON object payload');
  }
}
