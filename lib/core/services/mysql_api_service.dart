import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class MysqlApiService {
  MysqlApiService._();
  static final MysqlApiService instance = MysqlApiService._();

  bool get isRemoteConfigured => AppConstants.mysqlApiUrl.isNotEmpty;

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefAuthToken);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefAuthToken, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefAuthToken);
  }

  Future<Map<String, dynamic>?> get(
    String path, {
    bool withAuth = true,
  }) async {
    if (!isRemoteConfigured) return null;
    final token = withAuth ? await getToken() : null;
    final uri = Uri.parse('${AppConstants.mysqlApiUrl}$path');
    final res = await http
        .get(
          uri,
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null;
  }

  Future<Map<String, dynamic>?> post(
    String path,
    Map<String, dynamic> body, {
    bool withAuth = false,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (!isRemoteConfigured) return null;
    final token = withAuth ? await getToken() : null;
    final uri = Uri.parse('${AppConstants.mysqlApiUrl}$path');
    final res = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    final err = jsonDecode(res.body) as Map<String, dynamic>;
    throw Exception(err['error'] ?? 'Permintaan ke server MySQL gagal');
  }

  Future<Map<String, dynamic>?> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    if (!isRemoteConfigured) return null;
    final token = await getToken();
    final uri = Uri.parse('${AppConstants.mysqlApiUrl}$path');
    final res = await http
        .put(
          uri,
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null;
  }
}
