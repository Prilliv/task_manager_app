import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/task.dart';
import 'tasks_provider.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final Task? task;
  const TaskFormScreen({super.key, this.task});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _titleController = TextEditingController();
  final _userIdController = TextEditingController(text: '1');
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _userIdController.text = widget.task!.userId.toString();
      _completed = widget.task!.completed;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _userIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.task != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Редагувати задачу' : 'Нова задача')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Назва задачі', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _userIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'User ID', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Виконано'),
              value: _completed,
              onChanged: (v) => setState(() => _completed = v),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final title = _titleController.text.trim();
                final userId = int.tryParse(_userIdController.text) ?? 1;
                if (title.isEmpty) return;

                if (isEdit) {
                  final updated = Task(
                    id: widget.task!.id,
                    userId: userId,
                    title: title,
                    completed: _completed,
                  );
                  ref.read(tasksProvider.notifier).updateTask(updated);
                } else {
                  ref.read(tasksProvider.notifier).createTask(title, userId);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
              child: Text(isEdit ? 'Зберегти' : 'Створити'),
            ),
          ],
        ),
      ),
    );
  }
}
