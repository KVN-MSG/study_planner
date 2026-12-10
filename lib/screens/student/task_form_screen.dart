import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/module_category.dart';
import '../../models/study_task.dart';
import '../../providers/category_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/task_utils.dart';
import '../../utils/validators.dart';

// Story 2 and 8: create a task and pick its module. Story 4: edit a task.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.existingTask});

  final StudyTask? existingTask; // null means we are adding a new task

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  String? _categoryId;
  DateTime? _dueDate;
  String? _dateError;
  bool _isSaving = false;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _categoryId = task?.categoryId;
    _dueDate = task?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365 * 2)),
    );
    if (picked != null && mounted) {
      setState(() {
        _dueDate = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _save(List<ModuleCategory> categories) async {
    final formOk = _formKey.currentState!.validate();
    setState(() => _dateError = _dueDate == null ? 'Please choose a due date' : null);
    if (!formOk || _dueDate == null) return;

    final matches = categories.where((c) => c.id == _categoryId);
    if (matches.isEmpty) return; // Module was deleted while the form was open
    final category = matches.first;
    final taskProvider = context.read<TaskProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await taskProvider.updateTask(widget.existingTask!.copyWith(
          title: _titleController.text.trim(),
          categoryId: category.id,
          categoryName: category.name,
          dueDate: dateOnly(_dueDate!),
        ));
      } else {
        await taskProvider.addTask(
          title: _titleController.text,
          category: category,
          dueDate: _dueDate!,
        );
      }
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(_isEditing ? 'Task updated' : 'Task added')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the task. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final categories = categoryProvider.categories;

    // If the old module was deleted by the admin, the student must pick a new one.
    final selectedId =
        categories.any((c) => c.id == _categoryId) ? _categoryId : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit task' : 'New task')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Task title',
                    hintText: 'e.g. Finish AE2 report',
                  ),
                  validator: validateTaskTitle,
                ),
                const SizedBox(height: 16),
                if (categoryProvider.isLoading)
                  const LinearProgressIndicator()
                else if (categories.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'There are no modules yet. Ask your admin to add one.',
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    initialValue: selectedId,
                    decoration: const InputDecoration(labelText: 'Module'),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (value) => setState(() => _categoryId = value),
                    validator: (value) =>
                        value == null ? 'Please choose a module' : null,
                  ),
                if (_isEditing && selectedId == null && categories.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Previous module "${widget.existingTask!.categoryName}" no longer exists.',
                    ),
                  ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _dueDate == null
                        ? 'Choose due date'
                        : 'Due ${formatDate(_dueDate!)}',
                  ),
                ),
                if (_dateError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _dateError!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: (_isSaving || categories.isEmpty)
                      ? null
                      : () => _save(categories),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Add task'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
