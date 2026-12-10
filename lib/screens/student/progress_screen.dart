import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/app_auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/task_utils.dart';
import '../../utils/validators.dart';

// Story 5: set a weekly goal. Story 6: see progress towards it.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  Future<void> _editGoal(BuildContext context, int currentGoal) async {
    final auth = context.read<AppAuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final newGoal = await showDialog<int>(
      context: context,
      builder: (_) => _GoalDialog(initialGoal: currentGoal),
    );
    if (newGoal == null) return; // User pressed cancel
    try {
      await auth.updateWeeklyGoal(newGoal);
      messenger.showSnackBar(
        SnackBar(content: Text('Weekly goal set to $newGoal tasks')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save your goal. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = context.watch<AppAuthProvider>().currentUser?.weeklyGoal ??
        AppUser.defaultWeeklyGoal;
    final taskProvider = context.watch<TaskProvider>();
    final done = taskProvider.completedThisWeek;
    final progress = goalProgress(done, goal);
    final colors = Theme.of(context).colorScheme;
    final weekStart = startOfWeek(DateTime.now());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'This week (from ${formatDate(weekStart)})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 160,
                  width: 160,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 12,
                        backgroundColor: colors.surfaceContainerHighest,
                      ),
                      Center(
                        child: Text(
                          '${(progress * 100).round()}%',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  '$done of $goal tasks completed',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  progress >= 1
                      ? 'Goal reached - well done!'
                      : '${goal - done} more to reach your goal',
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _editGoal(context, goal),
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text('Set weekly goal'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Open tasks',
                value: taskProvider.openCount,
                icon: Icons.pending_actions,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Overdue',
                value: taskProvider.overdueCount,
                icon: Icons.warning_amber,
                highlight: taskProvider.overdueCount > 0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  final String label;
  final int value;
  final IconData icon;
  final bool highlight; // Red when there are overdue tasks

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = highlight ? colors.error : colors.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({required this.initialGoal});

  final int initialGoal;

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialGoal}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(int.parse(_controller.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Weekly goal'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tasks to complete each week',
          ),
          validator: validateWeeklyGoal,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
