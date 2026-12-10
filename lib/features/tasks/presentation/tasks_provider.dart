import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/tasks_repository.dart';
import '../domain/task.dart';

final tasksRepositoryProvider = Provider((ref) => TasksRepository());

enum TaskFilter { all, active, completed }

final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);
final searchQueryProvider = StateProvider<String>((ref) => '');

final tasksProvider = StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  return TasksNotifier(ref.watch(tasksRepositoryProvider));
});

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final TasksRepository _repo;

  TasksNotifier(this._repo) : super(const AsyncValue.loading()) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = const AsyncValue.loading();
    try {
      final tasks = await _repo.getTasks();
      state = AsyncValue.data(tasks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createTask(String title, int userId) async {
    try {
      final newTask = await _repo.createTask(title, userId);
      state.whenData((tasks) {
        state = AsyncValue.data([newTask, ...tasks]);
      });
    } catch (e) {
      // JSONPlaceholder не зберігає, але повертає об'єкт
    }
  }

  Future<void> toggleCompleted(Task task) async {
    final updated = task.copyWith(completed: !task.completed);
    try {
      await _repo.updateTask(updated);
      state.whenData((tasks) {
        state = AsyncValue.data(tasks.map((t) => t.id == task.id ? updated : t).toList());
      });
    } catch (_) {
      state.whenData((tasks) {
        state = AsyncValue.data(tasks.map((t) => t.id == task.id ? updated : t).toList());
      });
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _repo.updateTask(task);
      state.whenData((tasks) {
        state = AsyncValue.data(tasks.map((t) => t.id == task.id ? task : t).toList());
      });
    } catch (_) {
      state.whenData((tasks) {
        state = AsyncValue.data(tasks.map((t) => t.id == task.id ? task : t).toList());
      });
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _repo.deleteTask(id);
    } catch (_) {}
    state.whenData((tasks) {
      state = AsyncValue.data(tasks.where((t) => t.id != id).toList());
    });
  }
}
