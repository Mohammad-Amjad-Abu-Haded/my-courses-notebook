import '../models/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> login(String email, String password);
  Future<AppUser> register(String fullName, String email, String password);
  Future<AppUser> updateProfile(String fullName);
  Future<void> logout();
}
