import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/app_user.dart';
import 'package:study_planner/models/module_category.dart';
import 'package:study_planner/providers/task_provider.dart';

import 'fakes.dart';

void main() {
  late FakeTaskRepository repository;
  late TaskProvider provider;

  setUp(() {
    repository = FakeTaskRepository();
    provider = TaskProvider(repository);
  });

  tearDown(() => provider.dispose());

  test('setUser listens to the logged-in student and exposes tasks sorted by due date', () async {
    // Arrange
    provider.setUser(testStudent);

    // Act
    repository.emit([
      makeTask(id: 'later', dueDate: DateTime(2026, 12, 20)),
      makeTask(id: 'sooner', dueDate: DateTime(2026, 12, 12)),
    ]);
    await Future<void>.delayed(Duration.zero); // Let the stream deliver

    // Assert
    expect(repository.watchedOwnerId, 'student1');
    expect(provider.isLoading, isFalse);
    expect(provider.tasks.map((t) => t.id), ['sooner', 'later']);
  });

  test('setUser does not load tasks for an admin', () {
    // Arrange
    const admin = AppUser(
      uid: 'admin1',
      name: 'Admin',
      email: 'admin@test.com',
      role: AppUser.adminRole,
      weeklyGoal: 5,
    );

    // Act
    provider.setUser(admin);

    // Assert
    expect(repository.watchedOwnerId, isNull);
    expect(provider.tasks, isEmpty);
  });

  test('addTask saves the task with the owner id and the chosen module', () async {
    // Arrange
    provider.setUser(testStudent);
    const module = ModuleCategory(id: 'm1', name: 'Software Engineering');

    // Act
    await provider.addTask(
      title: '  Revise testing  ',
      category: module,
      dueDate: DateTime(2026, 12, 15, 17, 45),
    );

    // Assert
    final saved = repository.added.single;
    expect(saved.ownerId, 'student1');
    expect(saved.title, 'Revise testing');
    expect(saved.categoryName, 'Software Engineering');
    expect(saved.dueDate, DateTime(2026, 12, 15)); // Time part removed
  });

  test('toggleComplete marks an open task done and records when', () async {
    // Arrange
    final task = makeTask(dueDate: DateTime(2026, 12, 12));

    // Act
    await provider.toggleComplete(task);

    // Assert
    final saved = repository.updated.single;
    expect(saved.isCompleted, isTrue);
    expect(saved.completedAt, isNotNull);
  });

  test('toggleComplete on a done task reopens it and clears the completed date', () async {
    // Arrange
    final task = makeTask(
      dueDate: DateTime(2026, 12, 12),
      isCompleted: true,
      completedAt: DateTime(2026, 12, 9),
    );

    // Act
    await provider.toggleComplete(task);

    // Assert
    final saved = repository.updated.single;
    expect(saved.isCompleted, isFalse);
    expect(saved.completedAt, isNull);
  });

    test('completedThisWeek and overdueCount use the injected clock', () async {
    // Arrange
    final fixedProvider = TaskProvider(
      repository,
      clock: () => DateTime(2026, 12, 10), // I fix today as Thursday 10 Dec
    );
    addTearDown(fixedProvider.dispose);
    fixedProvider.setUser(testStudent);

    // Act
    repository.emit([
      makeTask(
        id: 'thisWeek',
        dueDate: DateTime(2026, 12, 8),
        isCompleted: true,
        completedAt: DateTime(2026, 12, 8),
      ),
      makeTask(
        id: 'lastWeek',
        dueDate: DateTime(2026, 12, 3),
        isCompleted: true,
        completedAt: DateTime(2026, 12, 4),
      ),
      makeTask(id: 'late', dueDate: DateTime(2026, 12, 9)),
    ]);
    await Future<void>.delayed(Duration.zero);

    // Assert
    expect(fixedProvider.completedThisWeek, 1);
    expect(fixedProvider.overdueCount, 1);
    expect(fixedProvider.openCount, 1);
  });

  test('tasks returns the same sorted list until new data arrives', () async {
    // Arrange
    provider.setUser(testStudent);
    repository.emit([
      makeTask(id: 'b', dueDate: DateTime(2026, 12, 20)),
      makeTask(id: 'a', dueDate: DateTime(2026, 12, 12)),
    ]);
    await Future<void>.delayed(Duration.zero);

    // Act
    final first = provider.tasks;
    final second = provider.tasks;

    // Assert
    expect(identical(first, second), isTrue);
    expect(first.map((t) => t.id), ['a', 'b']);
  });

}
