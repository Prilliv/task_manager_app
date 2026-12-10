import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/task.dart';
import 'tasks_provider.dart';
import 'task_form_screen.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);
    final filter = ref.watch(taskFilterProvider);
    final search = ref.watch(searchQueryProvider);
    final connectivity = Connectivity();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої задачі'),
        actions: [
          StreamBuilder<List<ConnectivityResult>>(
            stream: connectivity.onConnectivityChanged,
            builder: (context, snapshot) {
              final results = snapshot.data ?? [];
              final online = results.any((r) => r != ConnectivityResult.none);
              return Icon(
                online ? Icons.wifi : Icons.wifi_off,
                color: online ? Colors.green : Colors.red,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Пошук по назві...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: TaskFilter.values.map((f) {
              return ChoiceChip(
                label: Text(f.name.toUpperCase()),
                selected: filter == f,
                onSelected: (_) => ref.read(taskFilterProvider.notifier).state = f,
              );
            }).toList(),
          ),
          tasksAsync.when(
            data: (tasks) {
              final filtered = tasks.where((t) {
                final matchFilter = filter == TaskFilter.all ||
                    (filter == TaskFilter.active && !t.completed) ||
                    (filter == TaskFilter.completed && t.completed);
                final matchSearch = search.isEmpty ||
                    t.title.toLowerCase().contains(search.toLowerCase());
                return matchFilter && matchSearch;
              }).toList();

              final activeCount = tasks.where((t) => !t.completed).length;
              final completedCount = tasks.where((t) => t.completed).length;

              return Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text('Активних: $activeCount | Виконаних: $completedCount',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final task = filtered[index];
                          return ListTile(
                            leading: Checkbox(
                              value: task.completed,
                              onChanged: (_) =>
                                  ref.read(tasksProvider.notifier).toggleCompleted(task),
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text('User ID: ${task.userId}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TaskFormScreen(task: task),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () =>
                                      ref.read(tasksProvider.notifier).deleteTask(task.id),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Expanded(child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(e.toString()),
                    ElevatedButton(
                      onPressed: () => ref.read(tasksProvider.notifier).loadTasks(),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TaskFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
