import 'package:pneumonia_project/models/users/examination.dart';

class Patient {
  final String id;
  final String name;
  final double bmi;
  final String gender;
  final int height;
  final int weight;
  final String? doctorName;
  final String? doctorId;
  final String birthdate;
  final String birthplace;
  final List<Examination> examinations;

  Patient({
    required this.id,
    required this.name,
    required this.bmi,
    required this.gender,
    required this.height,
    required this.weight,
    this.doctorName,
    this.doctorId,
    required this.birthdate,
    required this.birthplace,
    required this.examinations,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    var exams = <Examination>[];
    if (json['examinations'] != null) {
      exams = (json['examinations'] as List)
          .map((e) => Examination.fromJson(e))
          .toList();
    }

    return Patient(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      bmi: (json['bmi'] as num).toDouble(),
      gender: json['gender'] ?? '',
      height: (json['height'] as num).toInt(),
      weight: (json['weight'] as num).toInt(),
      doctorName: json['doctor']?['name'],
      doctorId: json['doctor']?['id'],
      birthdate: json['birthdate'] ?? '',
      birthplace: json['birthplace'] ?? '',
      examinations: exams,
    );
  }

  int getAge() {
    if (birthdate.isEmpty) return 0;
    final birthDate = DateTime.tryParse(birthdate);
    if (birthDate == null) return 0;

    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  @override
  String toString() {
    return 'Patient(id: $id, name: $name, gender: $gender, age: ${getAge()} th, '
        'height: $height cm, weight: $weight kg, bmi: $bmi, '
        'doctorName: $doctorName, birthplace: $birthplace, '
        'examinations: $examinations)';
  }
}
