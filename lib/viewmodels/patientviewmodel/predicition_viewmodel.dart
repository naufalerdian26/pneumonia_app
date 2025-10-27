import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
// ignore: depend_on_referenced_packages
import 'package:http_parser/http_parser.dart';

import '../homeviewmodel/home_viewmodel.dart';

class PredictionViewmodel with ChangeNotifier {
  bool _isLoading = false;
  String? _result;
  Map<String, double>? _allPredictions;
  String? _savedExaminationId;

  bool get isLoading => _isLoading;
  String? get result => _result;
  Map<String, double>? get allPredictions => _allPredictions;
  String? get savedExaminationId => _savedExaminationId;

  void reset() {
    _result = null;
    _allPredictions = null;
    _savedExaminationId = null;
    notifyListeners();
    debugPrint('PredictionViewmodel: state reset');
  }

  bool _isImage(File file) {
    final ext = extension(file.path).toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.bmp', '.webp'].contains(ext);
  }

  String _getMimeType(File file) {
    final ext = extension(file.path).toLowerCase();
    switch (ext) {
      case '.jpg':
      case '.jpeg':
        return 'jpeg';
      case '.png':
        return 'png';
      case '.bmp':
        return 'bmp';
      case '.webp':
        return 'webp';
      default:
        return 'jpeg';
    }
  }

  Future<void> sendPrediction({
    required String patientId,
    required String doctorId,
    required bool cough,
    required bool shortnessOfBreath,
    required bool chestPain,
    required bool fatigue,
    required bool lostAppetite,
    required bool pleuriticPain,
    required File xrayImage,
    required double temperature,
    required String tempMethod,
    required DateTime measuredAt,
    required int respRate,
    required int heartRate,
    required int bpSystolic,
    required int bpDiastolic,
    required int spo2,
    required String pattern,
    required bool wheeze,
    required bool cyanosis,
    required bool chestRetraction,
    required String sputumType,
    required String smokingStatus,
    required bool onOxygen,
    required int flow,
    required String device,
    required bool recentHospitalization,
    required DateTime therapyStart,
    required String summary,
  }) async {
    _isLoading = true;
    _result = null;
    notifyListeners();

    try {
      if (!_isImage(xrayImage)) {
        _result = "File tidak valid. Harus berupa gambar (jpg/png).";
        debugPrint('sendPrediction: File tidak valid: ${xrayImage.path}');
        _isLoading = false;
        notifyListeners();
        return;
      }

      var uri = Uri.parse("${HomeViewmodel.baseUrl}/examinations/predict");
      var request = http.MultipartRequest("POST", uri);

      final headers = await HomeViewmodel.getAuthHeaders();
      request.headers.addAll(headers);

      request.fields.addAll({
        'patientId': patientId,
        'doctorId': doctorId,
        'cough': cough.toString(),
        'shortness_of_breath': shortnessOfBreath.toString(),
        'chest_pain': chestPain.toString(),
        'fatigue': fatigue.toString(),
        'lost_appetite': lostAppetite.toString(),
        'pleuritic_pain': pleuriticPain.toString(),
        'temperature': temperature.toString(),
        'temp_method': tempMethod,
        'measured_at': measuredAt.toIso8601String(),
        'resp_rate': respRate.toString(),
        'heart_rate': heartRate.toString(),
        'bp_systolic': bpSystolic.toString(),
        'bp_diastolic': bpDiastolic.toString(),
        'spo2': spo2.toString(),
        'pattern': pattern,
        'wheeze': wheeze.toString(),
        'cyanosis': cyanosis.toString(),
        'chest_retraction': chestRetraction.toString(),
        'sputum_type': sputumType,
        'smoking_status': smokingStatus,
        'on_oxygen': onOxygen.toString(),
        'flow': flow.toString(),
        'device': device,
        'recent_hospitalization': recentHospitalization.toString(),
        'therapy_start': therapyStart.toIso8601String(),
        'summary': summary,
      });

      request.files.add(
        await http.MultipartFile.fromPath(
          'xray', // sesuaikan dengan field backend
          xrayImage.path,
          filename: basename(xrayImage.path),
          contentType: MediaType('image', _getMimeType(xrayImage)),
        ),
      );

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      debugPrint('sendPrediction: response status = ${response.statusCode}');
      debugPrint('sendPrediction: response body = $responseBody');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(responseBody);
        final prediction = decoded['data']['prediction'];
        final label = prediction['label'];
        final confidence = prediction['confidence'];

        _result = "$label (${confidence.toStringAsFixed(2)}%)";
        _allPredictions = Map<String, double>.from(
          prediction['all_predictions'].map(
            (k, v) => MapEntry(k, (v as num).toDouble()),
          ),
        );
        _savedExaminationId = decoded['data']['saved_examination_id'];
      } else {
        _result =
            "Gagal melakukan prediksi (Kode: ${response.statusCode}) - ${jsonDecode(responseBody)['message']}";
      }
    } catch (e, stackTrace) {
      _result = "Terjadi kesalahan: $e";
      debugPrint('sendPrediction: error = $e');
      debugPrint('$stackTrace');
    }

    _isLoading = false;
    notifyListeners();
  }
}
