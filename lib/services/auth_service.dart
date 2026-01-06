import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/account_model.dart';

class AuthService {
  static const String _apiKey = "09c92b4444e178498c7a514bdf5b8df5";
  static const String _baseUrl = "https://api.themoviedb.org/3";

  // STEP 1: Create request token
  Future<String> createRequestToken() async {
    final response = await http.get(
      Uri.parse("$_baseUrl/authentication/token/new?api_key=$_apiKey"),
    );

    final data = jsonDecode(response.body);
    return data['request_token'];
  }

  // STEP 2: Validate login
  Future<void> validateLogin({
    required String username,
    required String password,
    required String requestToken,
  }) async {
    final response = await http.post(
      Uri.parse(
        "$_baseUrl/authentication/token/validate_with_login?api_key=$_apiKey",
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "password": password,
        "request_token": requestToken,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Sai tài khoản hoặc mật khẩu");
    }
  }

  // STEP 3: Create session
  Future<String> createSession(String requestToken) async {
    final response = await http.post(
      Uri.parse("$_baseUrl/authentication/session/new?api_key=$_apiKey"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"request_token": requestToken}),
    );

    final data = jsonDecode(response.body);
    return data['session_id'];
  }

  // LOGIN FULL
  Future<String> login(String username, String password) async {
    final token = await createRequestToken();
    await validateLogin(
      username: username,
      password: password,
      requestToken: token,
    );
    return await createSession(token);
  }

  // ✅ GET ACCOUNT INFO (TMDB)
  Future<Account> getAccount(String sessionId) async {
    final response = await http.get(
      Uri.parse("$_baseUrl/account?api_key=$_apiKey&session_id=$sessionId"),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load account");
    }

    final data = jsonDecode(response.body);
    return Account.fromJson(data);
  }

  // ✅ LOGOUT TMDB
  Future<void> logout(String sessionId) async {
    final response = await http.delete(
      Uri.parse("$_baseUrl/authentication/session?api_key=$_apiKey"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"session_id": sessionId}),
    );

    if (response.statusCode != 200) {
      throw Exception("Logout failed");
    }
  }
}
