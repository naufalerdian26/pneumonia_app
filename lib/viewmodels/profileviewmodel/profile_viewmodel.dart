import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../homeviewmodel/home_viewmodel.dart';

class ProfileViewmodel with ChangeNotifier {
  bool _isLoading = false;
  String? _result;

  bool get isLoading => _isLoading;

  String? get result => _result;

  Future<bool> logout() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final uidBefore = prefs.getString('uid');
      debugPrint('UID: $uidBefore');
      await prefs.remove('uid');
      await prefs.remove('role');

      debugPrint('Logout berhasil');
      return true;
    } catch (e) {
      debugPrint('Gagal logout: $e');
      return false;
    }
  }

  Future<void> openAppSettingsHandler() async {
    await openAppSettings();
  }

  Future<bool> updateProfile({
    required String name,
    required String newPassword,
  }) async {
    _isLoading = true;
    _result = null; // Reset hasil sebelumnya
    notifyListeners();

    try {
      var uri = Uri.parse("${HomeViewmodel.baseUrl}/profile");
      final headers = await HomeViewmodel.getAuthHeaders();

      // Mengatur header Content-Type agar server tahu kita mengirim JSON
      headers['Content-Type'] = 'application/json';

      // Membuat body dalam format Map dan mengubahnya ke string JSON
      final Map<String, dynamic> body = {};
      if (name.isNotEmpty) {
        body['name'] = name;
      }
      if (newPassword.isNotEmpty) {
        body['password'] = newPassword;
      }

      // Periksa apakah ada data yang akan dikirim
      if (body.isEmpty) {
        _result = "Tidak ada data yang diubah.";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Menggunakan http.patch untuk mengirimkan permintaan
      final response = await http.patch(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _result = "Update profil berhasil!";
        debugPrint("Update berhasil. Status: ${response.statusCode}");
        debugPrint("Response Body: ${response.body}");
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _result =
            errorData['message'] ??
            "Update profil gagal. Kode: ${response.statusCode}";
        debugPrint("Update gagal. Status: ${response.statusCode}");
        debugPrint("Response Body: ${response.body}");
        return false;
      }
    } catch (e, stackTrace) {
      _result = "Terjadi kesalahan: $e";
      debugPrint('Error: $e');
      debugPrint('Stack Trace: $stackTrace');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
