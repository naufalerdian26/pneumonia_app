import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class LoginViewmodel with ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void setIsLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    setIsLoading(true);

    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    final url = Uri.parse('$baseUrl/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      debugPrint('HTTP status code: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['statusCode'] == 200 || data['statusCode'] == 201) {
        final token = data['data']['access_token'];

        // Decode token untuk dapatkan role
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        final role = decodedToken['role'];
        debugPrint('Role user: $role');

        // Simpan token dan role ke SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('uid', token);
        await prefs.setString('role', role);

        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint('Error saat login: $e');
      return false;
    } finally {
      setIsLoading(false);
    }
  }
}
