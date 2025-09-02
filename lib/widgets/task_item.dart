import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskItem extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool?> onToggle;

  const TaskItem({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(task.id),
      background: _swipeBg(alignEnd: false),
      secondaryBackground: _swipeBg(alignEnd: true),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // delete
          final ok = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Delete Task?'),
              content: Text('Delete "${task.title}"?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
          if (ok == true) onDelete();
          return ok ?? false;
        } else {
          // swipe right → toggle done
          onToggle(!task.isDone);
          return false;
        }
      },
      child: CheckboxListTile(
        value: task.isDone,
        onChanged: onToggle,
        title: Text(
          task.title,
          style: task.isDone
              ? const TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.grey,
                )
              : null,
        ),
        controlAffinity: ListTileControlAffinity.leading,
        secondary: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: onEdit,
        ),
      ),
    );
  }

  Widget _swipeBg({required bool alignEnd}) {
    return Container(
      color: alignEnd ? Colors.red : Colors.green,
      alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Icon(alignEnd ? Icons.delete : Icons.check, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            alignEnd ? 'Delete' : 'Done',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
