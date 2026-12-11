import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/module_category.dart';
import '../models/study_task.dart';
import '../repositories/task_repository.dart';
import '../utils/task_utils.dart';

// Keeps the logged-in student's tasks and works out their progress.
class TaskProvider extends ChangeNotifier {
  TaskProvider(this._repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now; // I let tests swap in a fixed clock

  final TaskRepository _repository;
  final DateTime Function() _clock;
  StreamSubscription<TaskListSnapshot>? _subscription;

  String? _ownerId;
  List<StudyTask> _tasks = [];
  List<StudyTask> _sortedTasks = const [];
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;

  List<StudyTask> get tasks => _sortedTasks;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;

  int get completedThisWeek => countCompletedThisWeek(_tasks, _clock());
  int get overdueCount => _tasks.where((t) => isOverdue(t, _clock())).length;
  int get openCount => _tasks.where((t) => !t.isCompleted).length;

  // Called by ChangeNotifierProxyProvider when the logged-in user changes.
  void setUser(AppUser? user) {
    final newOwnerId = (user == null || user.isAdmin) ? null : user.uid;
    if (newOwnerId == _ownerId && _errorMessage == null) return; // Same user, nothing to do
    _ownerId = newOwnerId;
    _subscription?.cancel();
    _tasks = [];
    _sortedTasks = const [];
    _errorMessage = null;
    _isOffline = false;
    if (newOwnerId == null) {
      _isLoading = false;
      return;
    }
    _isLoading = true;
    _subscription = _repository.watchTasks(newOwnerId).listen(
      (snapshot) {
        _tasks = snapshot.tasks;
        _sortedTasks = List.unmodifiable(sortByDueDate(snapshot.tasks)); // I sort once here instead of on every read
        _isOffline = snapshot.isFromCache;
        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load your tasks.';
        notifyListeners();
      },
    );
  }

  Future<void> addTask({
    required String title,
    required ModuleCategory category,
    required DateTime dueDate,
  }) {
    final ownerId = _ownerId;
    if (ownerId == null) return Future.value();
    final task = StudyTask(
      id: '', // Firestore makes the id
      ownerId: ownerId,
      title: title.trim(),
      categoryId: category.id,
      categoryName: category.name,
      dueDate: dateOnly(dueDate),
    );
    return _repository.addTask(task);
  }

  Future<void> updateTask(StudyTask task) {
    if (task.ownerId != _ownerId) return Future.value(); // I only change my own tasks
    return _repository.updateTask(task);
  }

  Future<void> toggleComplete(StudyTask task) {
    final nowDone = !task.isCompleted;
    final updated = task.copyWith(
      isCompleted: nowDone,
      completedAt: nowDone ? _clock() : null,
      clearCompletedAt: !nowDone, // Undo clears the date
    );
    return _repository.updateTask(updated);
  }

  Future<void> deleteTask(String taskId) {
    final isMine = _tasks.any((t) => t.id == taskId);
    if (!isMine) return Future.value(); // I only delete tasks I have loaded
    return _repository.deleteTask(taskId);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
