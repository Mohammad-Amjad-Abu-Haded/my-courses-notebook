import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../models/app_user.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._repository);

  final AuthRepository _repository;

  AppUser? user;

  Future<void> login(String email, String password) async {
    user = await _repository.login(email, password);
    notifyListeners();
  }

  Future<void> register(String fullName, String email, String password) async {
    user = await _repository.register(fullName, email, password);
    notifyListeners();
  }

  Future<void> updateProfile(String fullName) async {
    user = await _repository.updateProfile(fullName);
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.logout();
    user = null;
    notifyListeners();
  }
}
