
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JwtService {
  static const String _secretKey =
      'pickme';

  static const String _tokenKey = 'custom_jwt';

  Future<String> generateToken({
    required String userId,
    required String email,
    required String role,
  }) async {
    final jwt = JWT(
      {
        'user_id': userId,
        'email': email,
        'role': role,
      },
      issuer: 'school_project',
    );

    final token = jwt.sign(
      SecretKey(_secretKey),
      expiresIn: const Duration(days: 30),
    );

    return token;
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_tokenKey);
  }

  Future<Map<String, dynamic>?> verifyToken() async {
    try {
      final token = await getToken();

      if (token == null) return null;

      final jwt = JWT.verify(
        token,
        SecretKey(_secretKey),
      );

      return Map<String, dynamic>.from(jwt.payload as Map);
    } on JWTExpiredException {
      await removeToken();
      return null;
    } catch (e) {
      await removeToken();
      return null;
    }
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
  }
}
