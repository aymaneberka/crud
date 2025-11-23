import '../../data/api/auth_api_service.dart';
import '../../data/local/prefs_service.dart';
import '../../data/models/user.dart';

class AuthRepository {
  final AuthApiService api;
  final PrefsService prefs;

  AuthRepository({required this.api, required this.prefs});

  Future<User?> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final payload = await api.login(email: email, password: password);
    final token = payload['token'] as String?;
    final userData = payload['user'] as Map<String, dynamic>?;
    if (token != null) {
      await prefs.saveToken(token);
      await prefs.setRememberMe(rememberMe);
    }
    return userData != null ? User.fromJson(userData) : null;
  }

  Future<User?> register({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final payload = await api.register(email: email, password: password);
    final token = payload['token'] as String?;
    final userData = payload['user'] as Map<String, dynamic>?;
    if (token != null) {
      await prefs.saveToken(token);
      await prefs.setRememberMe(rememberMe);
    }
    return userData != null ? User.fromJson(userData) : null;
  }

  Future<void> logout() async {
    await prefs.saveToken(null);
    await prefs.setRememberMe(false);
  }

  bool shouldAutoLogin() =>
      prefs.getRememberMe() && (prefs.getToken()?.isNotEmpty ?? false);

  String? getToken() => prefs.getToken();
}
