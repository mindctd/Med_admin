import 'package:flutter/material.dart';
import 'package:flutter_med_admin/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo;

  AuthViewModel(this._repo);

  bool isLoading = false;
  String? error;

  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String role,
  }) async {
    try {
      isLoading = true;
      notifyListeners();
      await _repo.signUp(
        email: email,
        password: password,
        username: username,
        role: role,
      );
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      isLoading = true;
      notifyListeners();

      return await _repo.login(
        email: email,
        password: password,
      );
    } catch (e) {
      error = e.toString();
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
