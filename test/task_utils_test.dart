import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/utils/task_utils.dart';

import 'fakes.dart';

void main() {
  test('sortByDueDate puts the earliest open task first and completed tasks last', () {
    // Arrange
    final later = makeTask(id: 'later', dueDate: DateTime(2026, 12, 20));
    final soon = makeTask(id: 'soon', dueDate: DateTime(2026, 12, 11));
    final done = makeTask(id: 'done', dueDate: DateTime(2026, 12, 1), isCompleted: true);

    // Act
    final sorted = sortByDueDate([later, done, soon]);

    // Assert
    expect(sorted.map((t) => t.id), ['soon', 'later', 'done']);
  });

  test('isOverdue is true only for open tasks due before today', () {
    // Arrange
    final now = DateTime(2026, 12, 10, 15);
    final pastOpen = makeTask(dueDate: DateTime(2026, 12, 9));
    final dueToday = makeTask(dueDate: DateTime(2026, 12, 10));
    final pastDone = makeTask(dueDate: DateTime(2026, 12, 9), isCompleted: true);

    // Act
    final results = [pastOpen, dueToday, pastDone].map((t) => isOverdue(t, now)).toList();

    // Assert
    expect(results, [true, false, false]);
  });

  test('countCompletedThisWeek ignores tasks completed before Monday', () {
    // Arrange
    final now = DateTime(2026, 12, 10); // A Thursday
    final tasks = [
      makeTask(id: 'a', dueDate: now, isCompleted: true, completedAt: DateTime(2026, 12, 7, 9)),
      makeTask(id: 'b', dueDate: now, isCompleted: true, completedAt: DateTime(2026, 12, 6, 23)),
      makeTask(id: 'c', dueDate: now),
    ];

    // Act
    final count = countCompletedThisWeek(tasks, now);

    // Assert
    expect(count, 1);
  });

  test('goalProgress is capped at 100 percent and safe for a zero goal', () {
    // Arrange
    const completed = 8;

    // Act
    final overGoal = goalProgress(completed, 5);
    final zeroGoal = goalProgress(completed, 0);

    // Assert
    expect(overGoal, 1.0);
    expect(zeroGoal, 0.0);
  });

  test('startOfWeek returns the Monday at midnight', () {
    // Arrange
    final sunday = DateTime(2026, 12, 13, 18, 30);

    // Act
    final result = startOfWeek(sunday);

    // Assert
    expect(result, DateTime(2026, 12, 7));
  });
}
