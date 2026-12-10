import 'package:flutter/material.dart';

import '../models/study_task.dart';
import '../utils/task_utils.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final StudyTask task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final overdue = isOverdue(task, DateTime.now());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onEdit,
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null, // Strike out done tasks
            color: task.isCompleted ? colors.outline : null,
          ),
        ),
        subtitle: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${task.categoryName} • Due ${formatDate(task.dueDate)}'),
              if (overdue)
                TextSpan(
                  text: '  OVERDUE',
                  style: TextStyle(color: colors.error, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: 'Delete task',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
