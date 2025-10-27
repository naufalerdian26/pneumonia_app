import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeViewmodel with ChangeNotifier {
  bool _isLoading = false;

  int _doctorCount = 0;
  int _staffCount = 0;
  int _patientCount = 0;

  String? _name;
  String? _email;
  String? _role;

  Map<String, int> _symptomCounts = {};
  Map<String, int> _predictionResults = {};

  Map<String, int> get symptomCounts => _symptomCounts;

  Map<String, int> get predictionResults => _predictionResults;

  int get doctorCount => _doctorCount;

  int get staffCount => _staffCount;

  int get patientCount => _patientCount;

  bool get isLoading => _isLoading;

  String get userName => _name ?? '-';

  String get email => _email ?? '-';

  String get role => _role ?? '';

  static final String baseUrl = dotenv.env['API_BASE_URL'] ?? '';

  void setIsLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('uid');

    if (token == null) {
      throw Exception(
        'Token otentikasi tidak ditemukan. Pengguna mungkin belum login.',
      );
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> fetchUserCounts() async {
    setIsLoading(true);

    try {
      if (baseUrl.isEmpty) {
        throw Exception('API_BASE_URL tidak ditemukan');
      }

      final headers = await getAuthHeaders();
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString('uid');
      if (token != null) {
        final decoded = JwtDecoder.decode(token);
        _name = decoded['name'];
        _email = decoded['email'];
        _role = decoded['role'];
      }

      final patientsFuture = http.get(
        Uri.parse('$baseUrl/patients/doctor/count'),
        headers: headers,
      );

      final futures = [patientsFuture];

      if (_role != 'dokter') {
        final doctorsFuture = http.get(
          Uri.parse('$baseUrl/users/count/dokter'),
          headers: headers,
        );

        final staffFuture = http.get(
          Uri.parse('$baseUrl/users/count/staff'),
          headers: headers,
        );

        futures.addAll([doctorsFuture, staffFuture]);
      }

      final responses = await Future.wait(futures);
      final patientsRes = responses[0];

      http.Response? doctorsRes;
      http.Response? staffRes;

      if (_role != 'dokter') {
        doctorsRes = responses[1];
        staffRes = responses[2];
      }

      if (patientsRes.statusCode == 200) {
        final patientsData = jsonDecode(patientsRes.body);
        if (patientsData['statusCode'] == 200) {
          _patientCount = patientsData['data']['pasien'] ?? 0;
        }
      }

      if (_role != 'dokter') {
        if (doctorsRes != null && doctorsRes.statusCode == 200) {
          final doctorsData = jsonDecode(doctorsRes.body);
          if (doctorsData['statusCode'] == 200) {
            _doctorCount = doctorsData['data'] ?? 0;
          }
        }

        if (staffRes != null && staffRes.statusCode == 200) {
          final staffData = jsonDecode(staffRes.body);
          if (staffData['statusCode'] == 200) {
            _staffCount = staffData['data'] ?? 0;
          }
        }
      }
    } catch (e) {
      debugPrint('Error: $e');
      _patientCount = 0;
      _doctorCount = 0;
      _staffCount = 0;
      _name = null;
    } finally {
      setIsLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchSymptomCounts() async {
    try {
      final headers = await getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/examinations/symptoms/count'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['statusCode'] == 200 && data['data'] != null) {
          _symptomCounts = Map<String, int>.from(data['data']);
        }
        debugPrint('Symptom Counts: $_symptomCounts');
      } else {
        throw Exception(
          'Gagal mengambil data gejala (status: ${response.statusCode})',
        );
      }
    } catch (e) {
      debugPrint('Error fetchSymptomCounts: $e');
      _symptomCounts = {};
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchPredictionResults() async {
    try {
      final headers = await getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/examinations/prediction/results'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['statusCode'] == 200 && data['data'] != null) {
          _predictionResults = Map<String, int>.from(data['data']);
        }
      } else {
        throw Exception(
          'Gagal mengambil hasil prediksi (status: ${response.statusCode})',
        );
      }
    } catch (e) {
      debugPrint('Error fetchPredictionResults: $e');
      _predictionResults = {};
    } finally {
      notifyListeners();
    }
  }
}
