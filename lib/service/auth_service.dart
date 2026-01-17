import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService with ChangeNotifier {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  // ================= REGISTER =================
  Future<UserModel?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final user = await ApiService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }

      return user;
    } catch (e) {
      debugPrint("REGISTER ERROR: $e");
      return null;
    }
  }

  // ================= LOGIN =================
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await ApiService.login(
        email: email,
        password: password,
      );

      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }

      return user;
    } catch (e) {
      debugPrint("LOGIN ERROR: $e");
      return null;
    }
  }

  // ================= LOGOUT =================
  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
