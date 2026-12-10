import '../models/study_task.dart';

// Pure helper functions, kept here so they are easy to unit test.

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime startOfWeek(DateTime date) {
  final day = dateOnly(date);
  return day.subtract(Duration(days: day.weekday - 1)); // Weeks start on Monday
}

List<StudyTask> sortByDueDate(List<StudyTask> tasks) {
  final sorted = List<StudyTask>.of(tasks);
  sorted.sort((a, b) {
    if (a.isCompleted != b.isCompleted) {
      return a.isCompleted ? 1 : -1; // Open tasks go above completed ones
    }
    return a.dueDate.compareTo(b.dueDate); // Earliest deadline first
  });
  return sorted;
}

bool isOverdue(StudyTask task, DateTime now) {
  return !task.isCompleted && task.dueDate.isBefore(dateOnly(now));
}

int countCompletedThisWeek(List<StudyTask> tasks, DateTime now) {
  final weekStart = startOfWeek(now);
  return tasks
      .where((task) =>
          task.isCompleted &&
          task.completedAt != null &&
          !task.completedAt!.isBefore(weekStart))
      .length;
}

double goalProgress(int completed, int goal) {
  if (goal <= 0) return 0;
  return (completed / goal).clamp(0.0, 1.0).toDouble(); // Never above 100%
}

String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
