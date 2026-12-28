import 'package:firebase_auth/firebase_auth.dart' show User;
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository({AuthService? authService})
      : _authService = authService ?? AuthService();

  User? get currentUser => _authService.currentFirebaseUser;

  Future<void> setRememberMe(bool remember) {
    return _authService.setRememberMe(remember);
  }

  Future<UserModel> login(String email, String password) {
    return _authService.signInWithEmailPassword(
      email: email,
      password: password,
    );
  }

  Future<UserModel> register(String name, String email, String password) {
    return _authService.registerWithEmailPassword(
      name: name,
      email: email,
      password: password,
    );
  }

  Future<UserModel?> signInWithGoogle() {
    return _authService.signInWithGoogle();
  }

  Future<void> sendPasswordReset(String email) {
    return _authService.sendPasswordReset(email);
  }

  Future<void> logout() {
    return _authService.signOut();
  }
}
