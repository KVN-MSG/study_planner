import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import '../utils/auth_errors.dart';

// Holds who is logged in and their role. Screens listen to this.
class AppAuthProvider extends ChangeNotifier {
  AppAuthProvider(this._repository) {
    _authSubscription = _repository.authUidChanges().listen(_onUidChanged);
  }

  final AuthRepository _repository;
  StreamSubscription<String?>? _authSubscription;
  StreamSubscription<AppUser?>? _userSubscription;

  AppUser? _currentUser;
  bool _isCheckingSession = true; // True while we find out if someone is logged in
  bool _isLoading = false; // True while login or register is running
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isCheckingSession => _isCheckingSession;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _onUidChanged(String? uid) {
    _userSubscription?.cancel();
    if (uid == null) {
      _currentUser = null;
      _isCheckingSession = false;
      notifyListeners();
      return;
    }
    _isCheckingSession = true;
    notifyListeners();
    _userSubscription = _repository.watchUser(uid).listen(
      (user) {
        _currentUser = user;
        if (user != null || !_isLoading) {
          _isCheckingSession = false; // Keep waiting while register writes the profile
        }
        notifyListeners();
      },
      onError: (Object error) {
        _currentUser = null;
        _isCheckingSession = false;
        _errorMessage = 'Could not load your profile. Please log in again.';
        notifyListeners();
      },
    );
  }

  Future<bool> login(String email, String password) {
    return _run(() => _repository.login(email: email, password: password));
  }

  Future<bool> register(String name, String email, String password) {
    return _run(() => _repository.register(
          name: name,
          email: email,
          password: password,
        ));
  }

  Future<void> logout() => _repository.logout();

  Future<void> updateWeeklyGoal(int goal) async {
    final user = _currentUser;
    if (user == null) return;
    await _repository.updateWeeklyGoal(user.uid, goal);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Shared code for login and register: loading flag and error message.
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _userSubscription?.cancel();
    super.dispose();
  }
}
