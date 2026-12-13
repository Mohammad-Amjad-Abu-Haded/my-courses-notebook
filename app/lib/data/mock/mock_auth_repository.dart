import '../../models/app_user.dart';
import '../app_exception.dart';
import '../auth_repository.dart';
import 'mock_store.dart';

class MockAuthRepository implements AuthRepository {
  final Map<String, AppUser> _users = {};
  AppUser? _currentUser;

  @override
  Future<AppUser> login(String email, String password) async {
    await simulateDelay();
    return _currentUser = _users.putIfAbsent(email, () => _createUser(email, email.split('@').first));
  }

  @override
  Future<AppUser> register(String fullName, String email, String password) async {
    await simulateDelay();
    if (_users.containsKey(email)) throw const AppException('This email is already registered');
    return _currentUser = _users[email] = _createUser(email, fullName);
  }

  @override
  Future<AppUser> updateProfile(String fullName) async {
    await simulateDelay();
    final user = _currentUser!;
    final updated = AppUser(
      id: user.id,
      email: user.email,
      fullName: fullName,
      avatarUrl: user.avatarUrl,
      createdAt: user.createdAt,
    );
    return _currentUser = _users[user.email] = updated;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  AppUser _createUser(String email, String fullName) {
    return AppUser(id: _users.length + 1, email: email, fullName: fullName, createdAt: DateTime.now());
  }
}
