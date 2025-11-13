import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smarttask_app/features/home/task_repository.dart';
import 'package:smarttask_app/model/task_model.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepository(),
);

final taskListProvider =
    AsyncNotifierProvider<TaskListNotifier, List<TaskModel>>(
      () => TaskListNotifier(),
    );

class TaskListNotifier extends AsyncNotifier<List<TaskModel>> {
  late final TaskRepository _repo;

  @override
  Future<List<TaskModel>> build() async {
    _repo = ref.read(taskRepositoryProvider);
    return await _repo.getTasks();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final list = await _repo.getTasks();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// ✅ Create a new task
  Future<void> addTask(
    String title, {
    String? description,
    TaskStatus status = TaskStatus.todo,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.createTask(title, description: description, status: status);
      final list = await _repo.getTasks();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// ✅ Delete task
  Future<void> deleteTask(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repo.deleteTask(id);
      final list = await _repo.getTasks();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// ✅ Update task (e.g. mark completed)
  Future<void> updateTask(String id, Map<String, dynamic> updates) async {
    state = const AsyncValue.loading();
    try {
      await _repo.updateTask(id, updates);
      final list = await _repo.getTasks();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> changeStatus(String id, TaskStatus status) async {
    await updateTask(id, {'status': status});
  }
}
