import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  late final StreamSubscription<User?> _authSubscription;

  User? _user;
  User? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository() {
    _user = _repository.currentUser;
    _authSubscription = _repository.authStateChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  Future<void> login(String email, String password) async {
    await _runAuthAction(
          () => _repository.signIn(email: email, password: password),
    );
  }

  Future<void> register(String email, String password) async {
    await _runAuthAction(
          () => _repository.signUp(email: email, password: password),
    );
  }

  Future<void> logout() async {
    await _repository.signOut();
  }

  Future<void> _runAuthAction(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();

    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _mapAuthError(String code) {
    return switch (code) {
      'user-not-found' || 'invalid-credential' =>
      'Invalid email or password.',
      'wrong-password' => 'Incorrect password.',
      'email-already-in-use' => 'An account already exists for that email.',
      'invalid-email' => 'Please enter a valid email address.',
      'weak-password' => 'Password should be at least 6 characters.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      _ => 'Authentication failed. Please try again.',
    };
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
