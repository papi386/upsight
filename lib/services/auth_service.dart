import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.id);
    await prefs.setString('user_email', user.email ?? '');
    await prefs.setString('face_signature', user.faceSignature ?? '');
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('user_id');
    if (id == null) return null;
    final email = prefs.getString('user_email');
    final sig = prefs.getString('face_signature');
    return User(
        id: id, email: email, faceSignature: sig, createdAt: DateTime.now());
  }

  Future<bool> signupWithEmail(String email, String password) async {
    if (email.isEmpty || password.length < 6) return false;
    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = User(id: userId, email: email, createdAt: DateTime.now());
    await saveUser(user);
    return true;
  }

  Future<bool> loginWithEmail(String email, String password) async {
    if (email.isEmpty || password.isEmpty) return false;
    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = User(id: userId, email: email, createdAt: DateTime.now());
    await saveUser(user);
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_email');
    await prefs.remove('face_signature');
  }
}
