import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/study_task.dart';

abstract class TaskRepository {
  Stream<List<StudyTask>> watchTasks(String ownerId);
  Future<void> addTask(StudyTask task);
  Future<void> updateTask(StudyTask task);
  Future<void> deleteTask(String taskId);
}

class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _tasks => _db.collection('tasks');

  @override
  Stream<List<StudyTask>> watchTasks(String ownerId) {
    return _tasks
        .where('ownerId', isEqualTo: ownerId) // Only this student's tasks
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StudyTask.fromMap(doc.id, doc.data()))
            .toList());
  }

  @override
  Future<void> addTask(StudyTask task) async {
    await _tasks.add(task.toMap());
  }

  @override
  Future<void> updateTask(StudyTask task) {
    return _tasks.doc(task.id).update(task.toMap());
  }

  @override
  Future<void> deleteTask(String taskId) {
    return _tasks.doc(taskId).delete();
  }
}
