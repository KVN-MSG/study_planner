import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/module_category.dart';
import '../../providers/app_auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../utils/validators.dart';

// Story 7: the admin creates, edits and deletes module categories.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  Future<void> _addOrRename(BuildContext context, {ModuleCategory? category}) async {
    final provider = context.read<CategoryProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _CategoryDialog(
        initialName: category?.name,
        nameTaken: (value) => provider.nameExists(value, exceptId: category?.id),
      ),
    );
    if (name == null) return; // Cancelled
    try {
      if (category == null) {
        await provider.addCategory(name);
        messenger.showSnackBar(SnackBar(content: Text('Added "$name"')));
      } else {
        await provider.renameCategory(category.id, name);
        messenger.showSnackBar(SnackBar(content: Text('Renamed to "$name"')));
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the module. Try again.')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, ModuleCategory category) async {
    final provider = context.read<CategoryProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "${category.name}"?'),
        content: const Text(
          'Students will no longer be able to pick this module. '
          'Tasks that already use it keep the old name.',
        ),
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
      await provider.deleteCategory(category.id);
      messenger.showSnackBar(SnackBar(content: Text('Deleted "${category.name}"')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not delete the module. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppAuthProvider>().currentUser;
    final provider = context.watch<CategoryProvider>();
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Modules'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AppAuthProvider>().logout(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: Text('Signed in as ${user?.name ?? 'admin'}'),
              subtitle: Text('${categories.length} module categories'),
            ),
          ),
          Expanded(child: _buildList(context, provider, categories)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrRename(context),
        icon: const Icon(Icons.add),
        label: const Text('Add module'),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    CategoryProvider provider,
    List<ModuleCategory> categories,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorMessage != null) {
      return Center(child: Text(provider.errorMessage!));
    }
    if (categories.isEmpty) {
      return const Center(
        child: Text('No modules yet.\nTap "Add module" to create one.',
            textAlign: TextAlign.center),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(category.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Rename',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _addOrRename(context, category: category),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, category),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.initialName, required this.nameTaken});

  final String? initialName;
  final bool Function(String name) nameTaken;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName == null ? 'New module' : 'Rename module'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Module name',
            hintText: 'e.g. LDSCI6206 Software Engineering',
          ),
          validator: (value) {
            final error = validateCategoryName(value);
            if (error != null) return error;
            if (widget.nameTaken(value!)) return 'This module already exists';
            return null;
          },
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
