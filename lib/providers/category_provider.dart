import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/module_category.dart';
import '../repositories/category_repository.dart';

// Module categories: admins manage them, students pick from them.
class CategoryProvider extends ChangeNotifier {
  CategoryProvider(this._repository);

  final CategoryRepository _repository;
  StreamSubscription<List<ModuleCategory>>? _subscription;

  String? _userId;
  List<ModuleCategory> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ModuleCategory> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Only listen while someone is logged in, because the rules block guests.
  void setUser(AppUser? user) {
    if (user?.uid == _userId && _errorMessage == null) return;
    _userId = user?.uid;
    _subscription?.cancel();
    _categories = [];
    _errorMessage = null;
    if (user == null) {
      _isLoading = false;
      return;
    }
    _isLoading = true;
    _subscription = _repository.watchCategories().listen(
      (categories) {
        _categories = categories;
        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load modules.';
        notifyListeners();
      },
    );
  }

  bool nameExists(String name, {String? exceptId}) {
    final wanted = name.trim().toLowerCase();
    return _categories.any(
      (c) => c.id != exceptId && c.name.toLowerCase() == wanted, // No duplicates
    );
  }

  Future<void> addCategory(String name) => _repository.addCategory(name);

  Future<void> renameCategory(String id, String name) =>
      _repository.renameCategory(id, name);

  Future<void> deleteCategory(String id) => _repository.deleteCategory(id);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
