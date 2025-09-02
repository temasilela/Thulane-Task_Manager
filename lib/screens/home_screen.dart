import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../widgets/task_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> _tasks = [];
  final _storage = StorageService();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await _storage.load();
    setState(() {
      _tasks
        ..clear()
        ..addAll(tasks);
      _loading = false;
    });
  }

  Future<void> _saveTasks() async => _storage.save(_tasks);

  Future<void> _addTask(String title) async {
    if (title.trim().isEmpty) return;
    setState(() {
      _tasks.add(Task(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title.trim(),
      ));
    });
    await _saveTasks();
  }

  Future<void> _editTask(Task task, String newTitle) async {
    setState(() => task.title = newTitle.trim());
    await _saveTasks();
  }

  Future<void> _toggleDone(Task task, bool? value) async {
    setState(() => task.isDone = value ?? false);
    await _saveTasks();
  }

  Future<void> _deleteTask(Task task) async {
    setState(() => _tasks.removeWhere((t) => t.id == task.id));
    await _saveTasks();
  }

  Future<void> _showAddOrEditDialog({Task? existing}) async {
    final controller = TextEditingController(text: existing?.title ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Task' : 'Edit Task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter task title',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (existing == null) {
                _addTask(controller.text);
              } else {
                _editTask(existing, controller.text);
              }
            },
            child: Text(existing == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          if (_tasks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.cleaning_services),
              tooltip: 'Clear Completed',
              onPressed: () async {
                setState(() => _tasks.removeWhere((t) => t.isDone));
                await _saveTasks();
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? const Center(child: Text('No tasks yet. Tap + to add.'))
              : ListView.separated(
                  itemCount: _tasks.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final task = _tasks[i];
                    return TaskItem(
                      task: task,
                      onEdit: () => _showAddOrEditDialog(existing: task),
                      onDelete: () => _deleteTask(task),
                      onToggle: (val) => _toggleDone(task, val),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOrEditDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
