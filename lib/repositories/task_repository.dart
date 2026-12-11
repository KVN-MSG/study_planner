import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/study_task.dart';

// The student's tasks plus whether they came from the device cache
// (true when the phone is offline and Firestore cannot reach the server).
class TaskListSnapshot {
  const TaskListSnapshot(this.tasks, {this.isFromCache = false});

  final List<StudyTask> tasks;
  final bool isFromCache;
}

abstract class TaskRepository {
  Stream<TaskListSnapshot> watchTasks(String ownerId);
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
    Stream<TaskListSnapshot> watchTasks(String ownerId) {
    return _tasks
        .where('ownerId', isEqualTo: ownerId) // Only this student's tasks
        // Also emit when only the metadata changes, so the app notices
        // going offline and coming back online.
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => TaskListSnapshot(
              snapshot.docs
                  .map((doc) => StudyTask.fromMap(doc.id, doc.data()))
                  .toList(),
              isFromCache: snapshot.metadata.isFromCache,
            ));
  }

  // Offline, Firestore saves a write to the device cache straight away and
  // the stream above shows it, but the Future only completes once the server
  // confirms it. Awaiting it would leave the UI spinning until the phone is
  // back online, so I start the write and return without waiting.
  @override
  Future<void> addTask(StudyTask task) async {
    unawaited(_tasks.doc().set(task.toMap()).catchError(_logWriteError));
  }

  @override
  Future<void> updateTask(StudyTask task) async {
    unawaited(
        _tasks.doc(task.id).update(task.toMap()).catchError(_logWriteError));
  }

  @override
  Future<void> deleteTask(String taskId) async {
    unawaited(_tasks.doc(taskId).delete().catchError(_logWriteError));
  }

  // If the server later rejects a write (e.g. security rules), Firestore
  // removes it from the cache and the stream updates the list again.
  static void _logWriteError(Object error) =>
      debugPrint('Task write failed: $error');
}
