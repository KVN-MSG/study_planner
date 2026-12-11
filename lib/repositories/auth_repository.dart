import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../utils/auth_errors.dart';

// Repository pattern: screens and providers never call Firebase directly.
abstract class AuthRepository {
  Stream<String?> authUidChanges();
  Stream<AppUser?> watchUser(String uid);
  Future<void> register({
    required String name,
    required String email,
    required String password,
  });
  Future<void> login({required String email, required String password});
  Future<void> logout();
  Future<void> updateWeeklyGoal(String uid, int goal);
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  @override
  Stream<String?> authUidChanges() {
    return _auth.authStateChanges().map((user) => user?.uid); // null when logged out
  }

  @override
  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null; // Profile not written yet
      return AppUser.fromMap(doc.id, data);
    });
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      final profile = AppUser(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        role: AppUser.studentRole, // Every new account starts as a student
        weeklyGoal: AppUser.defaultWeeklyGoal,
      );
      await _users.doc(uid).set({
        ...profile.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(friendlyAuthMessage(e.code));
    }
  }

  @override
  Future<void> login({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(friendlyAuthMessage(e.code));
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<void> updateWeeklyGoal(String uid, int goal) async {
    // Not awaited so the goal dialog closes even when offline;
    // the user stream picks up the new goal from the local cache.
    unawaited(_users
        .doc(uid)
        .update({'weeklyGoal': goal}).catchError((Object error) {
      debugPrint('Weekly goal update failed: $error');
    }));
  }
}
