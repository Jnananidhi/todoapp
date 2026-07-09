import 'package:flutter/material.dart';

import '../../models/todo.dart';


class TodoTile extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TodoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: todo.isCompleted,
        onChanged: (_) => onToggle(),
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          decoration:
              todo.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
          color: todo.isCompleted ? Colors.grey : null,
        ),
      ),
      subtitle: Row(
        children: [
          Icon(
            todo.isSynced ? Icons.cloud_done : Icons.cloud_off,
            size: 14,
            color: todo.isSynced ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 4),
          Text(
            todo.isSynced ? 'Synced' : 'Pending sync',
            style: TextStyle(
              fontSize: 12,
              color: todo.isSynced ? Colors.green : Colors.orange,
            ),
          ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
      ),
    );
  }
}
