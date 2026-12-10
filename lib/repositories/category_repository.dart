import 'package:cloud_firestore/cloud_firestore.dart';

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

  @override
  Future<void> addCategory(String name) async {
    await _categories.add({
      'name': name.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> renameCategory(String id, String name) {
    return _categories.doc(id).update({'name': name.trim()});
  }

  @override
  Future<void> deleteCategory(String id) {
    return _categories.doc(id).delete();
  }
}
