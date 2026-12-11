import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/module_category.dart';

abstract class CategoryRepository {
  Stream<List<ModuleCategory>> watchCategories();
  Future<void> addCategory(String name);
  Future<void> renameCategory(String id, String name);
  Future<void> deleteCategory(String id);
}

class FirestoreCategoryRepository implements CategoryRepository {
  FirestoreCategoryRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('categories');

  @override
  Stream<List<ModuleCategory>> watchCategories() {
    return _categories
        .orderBy('name') // A to Z
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ModuleCategory.fromMap(doc.id, doc.data()))
            .toList());
  }

  // Writes are not awaited, same reason as in task_repository.dart:
  // offline the Future only completes when the server confirms the write.
  @override
  Future<void> addCategory(String name) async {
    unawaited(_categories.doc().set({
      'name': name.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }).catchError(_logWriteError));
  }

  @override
  Future<void> renameCategory(String id, String name) async {
    unawaited(_categories
        .doc(id)
        .update({'name': name.trim()}).catchError(_logWriteError));
  }

  @override
  Future<void> deleteCategory(String id) async {
    unawaited(_categories.doc(id).delete().catchError(_logWriteError));
  }

  static void _logWriteError(Object error) =>
      debugPrint('Category write failed: $error');
}
