import 'package:flutter/material.dart';
import 'package:stockly/core/services/api_exception.dart';
import 'package:stockly/feature/auth/data/model/user_model.dart';
import 'package:stockly/feature/auth/data/repositories/user_repositories.dart';

class AuthProvider extends ChangeNotifier {
  final UserRepository _repository;

  AuthProvider(this._repository);

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  // Used by the splash screen to decide the next screen.
  Future<bool> checkSession() async {
    _user = await _repository.restoreSession();
    notifyListeners();
    return isLoggedIn;
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(
      () => _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) {
    return _run(
      () => _repository.signIn(email: email, password: password),
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<UserModel> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await action();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Unexpected error, please try again';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}