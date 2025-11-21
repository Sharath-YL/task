import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/service_locator.dart';
import '../../core/utils/result.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthRepository? repository})
    : _repository = repository ?? sl<AuthRepository>() {
    _user = _repository.currentUser;
    _authSub = _repository.onAuthStateChange.listen((event) {
      _user = event.session?.user;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  StreamSubscription<AuthState>? _authSub;

  User? _user;
  User? get user => _user;
  bool get isAuthenticated => _user != null;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  UserProfile? get profile =>
      _user == null ? null : UserProfile(id: _user!.id, email: _user!.email!);

  Future<Result<UserProfile>> signIn(String email, String password) async {
    _setLoading(true);
    try {
      final user = await _repository.signIn(email: email, password: password);
      final profile = UserProfile(id: user!.id, email: user.email!);
      _error = null;
      return Success(profile);
    } catch (err, stack) {
      _error = err.toString();
      return Failure(err, stack);
    } finally {
      _setLoading(false);
    }
  }

  Future<Result<UserProfile>> signUp(String email, String password) async {
    _setLoading(true);
    try {
      final user = await _repository.signUp(email: email, password: password);
      final profile = UserProfile(id: user!.id, email: user.email!);
      _error = null;
      return Success(profile);
    } catch (err, stack) {
      _error = err.toString();
      return Failure(err, stack);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
