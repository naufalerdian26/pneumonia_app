import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pneumonia_project/models/users/patient.dart';
import 'package:pneumonia_project/viewmodels/homeviewmodel/home_viewmodel.dart';

class PatientsViewmodel with ChangeNotifier {
  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = false;

  List<Patient> get patients => _patients;
  Patient? get selectedPatient => _selectedPatient;
  bool get isLoading => _isLoading;

  set isLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Fetch daftar pasien
  Future<void> fetchPatients({int page = 1, String search = ''}) async {
    try {
      isLoading = true;

      final headers = await HomeViewmodel.getAuthHeaders();
      final url =
          '${HomeViewmodel.baseUrl}/patients?withExamination=true&page=$page&search=$search';

      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['statusCode'] == 200 && jsonData['data'] != null) {
          final dataList = jsonData['data']['data'] as List<dynamic>;
          _patients = dataList.map((e) => Patient.fromJson(e)).toList();
          debugPrint("✅ Berhasil memuat ${_patients.length} pasien");
        } else {
          _patients = [];
          debugPrint("⚠️ Data pasien kosong");
        }
      } else {
        _patients = [];
        debugPrint('❌ Gagal fetchPatients: ${response.statusCode}');
      }
    } catch (e) {
      _patients = [];
      debugPrint('⚠️ Error fetchPatients: $e');
    } finally {
      isLoading = false;
    }
  }

  /// Ambil detail pasien + riwayat pemeriksaan
  Future<void> getHistory(String patientId) async {
    try {
      isLoading = true;

      final headers = await HomeViewmodel.getAuthHeaders();
      final url = '${HomeViewmodel.baseUrl}/patients/$patientId';

      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['statusCode'] == 200 && jsonData['data'] != null) {
          final patientData = jsonData['data'];
          _selectedPatient = Patient.fromJson(patientData);
          debugPrint(
            "✅ Data pasien berhasil diambil: ${_selectedPatient?.name}",
          );
        } else {
          _selectedPatient = null;
          debugPrint('⚠️ Data pasien tidak ditemukan');
        }
      } else {
        _selectedPatient = null;
        debugPrint('❌ Gagal mengambil detail pasien: ${response.statusCode}');
      }
    } catch (e) {
      _selectedPatient = null;
      debugPrint('⚠️ Error getHistory: $e');
    } finally {
      isLoading = false;
    }
  }

  /// Hapus pasien
  Future<void> deletePatient(String patientId) async {
    isLoading = true;
    try {
      final headers = await HomeViewmodel.getAuthHeaders();
      final url = '${HomeViewmodel.baseUrl}/patients/$patientId';

      final response = await http.delete(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['statusCode'] == 200) {
          _patients.removeWhere((p) => p.id == patientId);
          debugPrint('✅ Pasien dengan ID $patientId berhasil dihapus');
        } else {
          debugPrint('⚠️ Response data tidak valid saat menghapus pasien');
        }
      } else {
        debugPrint('❌ Gagal menghapus pasien: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('⚠️ Error deletePatient: $e');
    } finally {
      isLoading = false;
    }
  }
}
