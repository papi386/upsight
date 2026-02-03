import '../models/user.dart';
import 'database_service.dart';

class AuthService {
  final DatabaseService _db = DatabaseService();

  /// Sign up — now requires a username.
  Future<bool> signupWithEmail(String email, String password, String username) async {
    if (email.isEmpty || password.length < 6 || username.trim().isEmpty) return false;
    if (await _db.emailExists(email)) return false;

    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = User(
      id:        userId,
      email:     email,
      username:  username.trim(),
      createdAt: DateTime.now(),
    );

    final inserted = await _db.insertUser(user, password);
    if (!inserted) return false;

    await _db.saveSession(userId);
    return true;
  }

  /// Log in with email + password.
  Future<bool> loginWithEmail(String email, String password) async {
    if (email.isEmpty || password.isEmpty) return false;

    final user = await _db.authenticateUser(email, password);
    if (user == null) return false;

    await _db.saveSession(user.id);
    return true;
  }

  /// Returns whoever is logged in right now.
  Future<User?> getCurrentUser() async {
    return await _db.getSessionUser();
  }

  /// Persists a User directly (used by face-auth signup).
  Future<void> saveUser(User user) async {
    await _db.insertUser(user, '');
    await _db.saveSession(user.id);
  }

  /// Clears the session. User data stays.
  Future<void> logout() async {
    await _db.clearSession();
  }
}