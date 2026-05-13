import 'package:flutter_med_admin/services/auth_service.dart';
import 'package:flutter_med_admin/services/user_service.dart';

class AuthRepository {
  final AuthService _authService;
  final UserService _userService;

  AuthRepository(this._authService, this._userService);

  Future<void> signUp({
    required String email,
    required String password,
    required String username,
    required String role,
  }) async {
    // 1. สมัคร auth
    final credential =
        await _authService.signUp(email, password);

    // 2. เก็บข้อมูล user
    await _userService.createUser(
      uid: credential.user!.uid,
      email: email,
      username: username,
      role: role,
    );
  }
  
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final credential =
        await _authService.login(email, password);

    final user =
        await _userService.getUser(credential.user!.uid);

    return user['role'];
  }
}
