import 'dart:convert';

class Examination {
  final String id;
  final DateTime createdAt;
  final bool cough;
  final bool shortnessOfBreath;
  final bool chestPain;
  final bool fatigue;
  final bool pleuriticPain;
  final bool lostAppetite;
  final bool recentHospitalization;
  final String predictionResult;
  final double accuracy;
  final String doctorResult;
  final String doctorNote;
  final String xrayImagePath;
  final String summary;
  final String? comorbidities;

  final String smokingStatus;
  final String sputumType;
  final String status;
  final String treatmentRecommendation;
  final Map<String, double> allPredictions;

  final VitalSigns vitalSigns;
  final RespiratoryExam respiratoryExam;
  final OxygenSupport oxygenSupport;
  final Therapy therapy;

  Examination({
    required this.id,
    required this.createdAt,
    required this.cough,
    required this.shortnessOfBreath,
    required this.chestPain,
    required this.fatigue,
    required this.pleuriticPain,
    required this.lostAppetite,
    required this.recentHospitalization,
    required this.predictionResult,
    required this.accuracy,
    required this.doctorResult,
    required this.doctorNote,
    required this.xrayImagePath,
    required this.summary,
    required this.comorbidities,
    required this.smokingStatus,
    required this.sputumType,
    required this.status,
    required this.treatmentRecommendation,
    required this.allPredictions,
    required this.vitalSigns,
    required this.respiratoryExam,
    required this.oxygenSupport,
    required this.therapy,
  });

  factory Examination.fromJson(Map<String, dynamic> json) {
    final aiMeta = json['ai_metadata'] ?? {};
    final allPreds = aiMeta['all_predictions'] != null
        ? Map<String, double>.from(
            (aiMeta['all_predictions'] as Map).map(
              (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
            ),
          )
        : <String, double>{};

    return Examination(
      id: json['id'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      cough: json['cough'] ?? false,
      shortnessOfBreath: json['shortness_of_breath'] ?? false,
      chestPain: json['chest_pain'] ?? false,
      fatigue: json['fatigue'] ?? false,
      pleuriticPain: json['pleuritic_pain'] ?? false,
      lostAppetite: json['lost_appetite'] ?? false,
      recentHospitalization: json['recent_hospitalization'] ?? false,
      predictionResult: json['prediction_label'] ?? '',
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      doctorResult: json['doctor_result'] ?? '',
      doctorNote: json['doctor_note'] ?? '',
      xrayImagePath: json['xray_image_path'] ?? '',
      summary: json['summary'] ?? '',
      comorbidities: json['comorbidities'] as String?,
      smokingStatus: json['smoking_status'] ?? '',
      sputumType: json['sputum_type'] ?? '',
      status: json['status'] ?? '',
      treatmentRecommendation: aiMeta['recommendation'] ?? '',
      allPredictions: allPreds,
      vitalSigns: VitalSigns.fromJson(json['vitalSigns'] ?? {}),
      respiratoryExam: RespiratoryExam.fromJson(json['respiratoryExam'] ?? {}),
      oxygenSupport: OxygenSupport.fromJson(json['oxygenSupport'] ?? {}),
      therapy: Therapy.fromJson(json['therapy'] ?? {}),
    );
  }

  @override
  String toString() {
    return 'Examination(id: $id, date: ${createdAt.toIso8601String()}, '
        'predictionResult: $predictionResult, accuracy: $accuracy, '
        'doctorResult: $doctorResult, doctorNote: $doctorNote, '
        'summary: $summary, vitalSigns: $vitalSigns, respiratoryExam: $respiratoryExam, '
        'oxygenSupport: $oxygenSupport, therapy: $therapy)';
  }
}

class VitalSigns {
  final String id;
  final double temperature;
  final String tempMethod;
  final DateTime measuredAt;
  final int heartRate;
  final int respRate;
  final int bpSystolic;
  final int bpDiastolic;
  final int spo2;

  VitalSigns({
    required this.id,
    required this.temperature,
    required this.tempMethod,
    required this.measuredAt,
    required this.heartRate,
    required this.respRate,
    required this.bpSystolic,
    required this.bpDiastolic,
    required this.spo2,
  });

  factory VitalSigns.fromJson(Map<String, dynamic> json) => VitalSigns(
    id: json['id'] ?? '',
    temperature: (json['temperature'] ?? 0).toDouble(),
    tempMethod: json['temp_method'] ?? '',
    measuredAt: DateTime.tryParse(json['measured_at'] ?? '') ?? DateTime.now(),
    heartRate: json['heart_rate'] ?? 0,
    respRate: json['resp_rate'] ?? 0,
    bpSystolic: json['bp_systolic'] ?? 0,
    bpDiastolic: json['bp_diastolic'] ?? 0,
    spo2: json['spo2'] ?? 0,
  );

  @override
  String toString() {
    return 'VitalSigns(id : $id temp: $temperature°C, HR: $heartRate bpm, RR: $respRate, BP: $bpSystolic/$bpDiastolic mmHg, SpO2: $spo2%)';
  }
}

class RespiratoryExam {
  final String pattern;
  final bool wheeze;
  final bool chestRetraction;
  final bool cyanosis;

  RespiratoryExam({
    required this.pattern,
    required this.wheeze,
    required this.chestRetraction,
    required this.cyanosis,
  });

  factory RespiratoryExam.fromJson(Map<String, dynamic> json) =>
      RespiratoryExam(
        pattern: json['pattern'] ?? '',
        wheeze: json['wheeze'] ?? false,
        chestRetraction: json['chest_retraction'] ?? false,
        cyanosis: json['cyanosis'] ?? false,
      );

  @override
  String toString() {
    return 'RespiratoryExam(pattern: $pattern, wheeze: $wheeze, chestRetraction: $chestRetraction, cyanosis: $cyanosis)';
  }
}

class OxygenSupport {
  final bool onOxygen;
  final String device;
  final int flow;

  OxygenSupport({
    required this.onOxygen,
    required this.device,
    required this.flow,
  });

  factory OxygenSupport.fromJson(Map<String, dynamic> json) => OxygenSupport(
    onOxygen: json['on_oxygen'] ?? false,
    device: json['device'] ?? '',
    flow: json['flow'] ?? 0,
  );

  @override
  String toString() {
    return 'OxygenSupport(onOxygen: $onOxygen, device: $device, flow: $flow L/min)';
  }
}

class Therapy {
  final DateTime startedAt;
  final String? antibioticRegimen;
  final String supportive;

  Therapy({
    required this.startedAt,
    this.antibioticRegimen,
    required this.supportive,
  });

  factory Therapy.fromJson(Map<String, dynamic> json) => Therapy(
    startedAt: json['started_at'] != null
        ? DateTime.parse(json['started_at'])
        : DateTime.now(),
    antibioticRegimen: json['antibiotic_regimen'],
    supportive: json['supportive'] ?? '',
  );

  @override
  String toString() {
    return 'Therapy(startedAt: ${startedAt.toIso8601String()}, antibioticRegimen: $antibioticRegimen, supportive: $supportive)';
  }
}
