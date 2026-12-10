import 'package:cloud_firestore/cloud_firestore.dart';

class StudyTask {
  const StudyTask({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.dueDate,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String ownerId; // uid of the student who owns the task
  final String title;
  final String categoryId;
  final String categoryName; // Copy of the module name so the list shows it fast
  final DateTime dueDate;
  final bool isCompleted;
  final DateTime? completedAt; // Used to count tasks done this week

  factory StudyTask.fromMap(String id, Map<String, dynamic> data) {
    return StudyTask(
      id: id,
      ownerId: data['ownerId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      categoryName: data['categoryName'] as String? ?? '',
      dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isCompleted: data['isCompleted'] as bool? ?? false,
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'dueDate': Timestamp.fromDate(dueDate),
      'isCompleted': isCompleted,
      'completedAt': completedAt == null ? null : Timestamp.fromDate(completedAt!),
    };
  }

  StudyTask copyWith({
    String? id,
    String? title,
    String? categoryId,
    String? categoryName,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return StudyTask(
      id: id ?? this.id,
      ownerId: ownerId,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }
}
