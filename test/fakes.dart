import 'dart:async';

import 'package:study_planner/models/app_user.dart';
import 'package:study_planner/models/module_category.dart';
import 'package:study_planner/models/study_task.dart';
import 'package:study_planner/repositories/auth_repository.dart';
import 'package:study_planner/repositories/category_repository.dart';
import 'package:study_planner/repositories/task_repository.dart';
import 'package:study_planner/utils/auth_errors.dart';

// In-memory fakes that replace Firebase in unit tests.

class FakeTaskRepository implements TaskRepository {
  final _controller = StreamController<TaskListSnapshot>.broadcast();
  final List<StudyTask> added = [];
  final List<StudyTask> updated = [];
  final List<String> deleted = [];
  String? watchedOwnerId;

  // Pretend Firestore sent data. fromCache: true simulates being offline.
  void emit(List<StudyTask> tasks, {bool fromCache = false}) =>
      _controller.add(TaskListSnapshot(tasks, isFromCache: fromCache));

  @override
  Stream<TaskListSnapshot> watchTasks(String ownerId) {
    watchedOwnerId = ownerId;
    return _controller.stream;
  }

  @override
  Future<void> addTask(StudyTask task) async => added.add(task);

  @override
  Future<void> updateTask(StudyTask task) async => updated.add(task);

  @override
  Future<void> deleteTask(String taskId) async => deleted.add(taskId);
}

class FakeCategoryRepository implements CategoryRepository {
  final _controller = StreamController<List<ModuleCategory>>.broadcast();
  final List<String> added = [];
  final List<({String id, String name})> renamed = [];
  final List<String> deleted = [];
  int watchCount = 0; // How many times the provider subscribed

  // Pretend Firestore sent the category list.
  void emit(List<ModuleCategory> categories) => _controller.add(categories);

  // Pretend Firestore failed, e.g. permission denied.
  void emitError(Object error) => _controller.addError(error);

  bool get hasListener => _controller.hasListener;

  @override
  Stream<List<ModuleCategory>> watchCategories() {
    watchCount++;
    return _controller.stream;
  }

  @override
  Future<void> addCategory(String name) async => added.add(name);

  @override
  Future<void> renameCategory(String id, String name) async =>
      renamed.add((id: id, name: name));

  @override
  Future<void> deleteCategory(String id) async => deleted.add(id);
}

class FakeAuthRepository implements AuthRepository {
  final _uidController = StreamController<String?>.broadcast();
  final _userController = StreamController<AppUser?>.broadcast();
  String? loginErrorMessage; // Set this to make login fail

  void emitUid(String? uid) => _uidController.add(uid);
  void emitUser(AppUser? user) => _userController.add(user);

  @override
  Stream<String?> authUidChanges() => _uidController.stream;

  @override
  Stream<AppUser?> watchUser(String uid) => _userController.stream;

  @override
  Future<void> login({required String email, required String password}) async {
    if (loginErrorMessage != null) throw AuthFailure(loginErrorMessage!);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> logout() async => emitUid(null);

  @override
  Future<void> updateWeeklyGoal(String uid, int goal) async {}
}

StudyTask makeTask({
  String id = 't1',
  String title = 'Task',
  required DateTime dueDate,
  bool isCompleted = false,
  DateTime? completedAt,
}) {
  return StudyTask(
    id: id,
    ownerId: 'student1',
    title: title,
    categoryId: 'c1',
    categoryName: 'LDSCI6206',
    dueDate: dueDate,
    isCompleted: isCompleted,
    completedAt: completedAt,
  );
}

const AppUser testStudent = AppUser(
  uid: 'student1',
  name: 'Test Student',
  email: 'student@test.com',
  role: AppUser.studentRole,
  weeklyGoal: 5,
);