import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/app_user.dart';
import 'package:study_planner/models/study_task.dart';

import 'fakes.dart';

void main() {
  test('StudyTask keeps all its fields after toMap and fromMap', () {
    // Arrange
    final original = makeTask(
      id: 'abc',
      title: 'Write AE2 report',
      dueDate: DateTime(2026, 12, 11),
      isCompleted: true,
      completedAt: DateTime(2026, 12, 10, 14),
    );

    // Act
    final copy = StudyTask.fromMap('abc', original.toMap());

    // Assert
    expect(copy.title, original.title);
    expect(copy.dueDate, original.dueDate);
    expect(copy.isCompleted, isTrue);
    expect(copy.completedAt, original.completedAt);
    expect(copy.categoryName, 'LDSCI6206');
  });

  test('AppUser falls back to the student role and default goal when fields are missing', () {
    // Arrange
    final data = <String, dynamic>{'name': 'Sam', 'email': 'sam@test.com'};

    // Act
    final user = AppUser.fromMap('u1', data);

    // Assert
    expect(user.role, AppUser.studentRole);
    expect(user.isAdmin, isFalse);
    expect(user.weeklyGoal, AppUser.defaultWeeklyGoal);
  });
}
