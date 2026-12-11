import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/study_task.dart';
import '../../providers/task_provider.dart';
import '../../widgets/task_tile.dart';
import 'task_form_screen.dart';

// Story 3: tasks sorted by due date. Story 4: edit and delete. Story 6: tick done.
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, StudyTask task) async {
    final taskProvider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be removed for good.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await taskProvider.deleteTask(task.id);
      messenger.showSnackBar(const SnackBar(content: Text('Task deleted')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not delete the task. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final content = _buildContent(context, taskProvider);

    if (!taskProvider.isOffline) return content;
    // Offline: keep showing the cached list, with a banner above it.
    return Column(
      children: [
        const _OfflineBanner(),
        Expanded(child: content),
      ],
    );
  }

  Widget _buildContent(BuildContext context, TaskProvider taskProvider) {
    final tasks = taskProvider.tasks;

    if (taskProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (taskProvider.errorMessage != null) {
      return Center(child: Text(taskProvider.errorMessage!));
    }

    if (tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_available,
                size: 64,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              const Text(
                'No tasks yet.\nTap "Add task" to plan your first deadline.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 96), // Space for the add button
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskTile(
          task: task,
          onToggle: () => context.read<TaskProvider>().toggleComplete(task),
          onEdit: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => TaskFormScreen(existingTask: task)),
          ),
          onDelete: () => _confirmDelete(context, task),
        );
      },
    );
  }
}

// Shown at the top of the task list when there is no connection.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true, // Screen readers announce the change
      child: Container(
        width: double.infinity,
        color: colors.secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.cloud_off, size: 20, color: colors.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "You're offline. Changes are saved on this phone and will sync when you reconnect.",
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
