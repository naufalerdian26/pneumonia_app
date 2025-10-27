import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/custom/custom_checkbox.dart';
import 'package:pneumonia_project/custom/custom_date_picker.dart';
import 'package:pneumonia_project/custom/custom_drop_down.dart';
import 'package:pneumonia_project/custom/custom_form_field.dart';
import 'package:pneumonia_project/custom/custom_text.dart';
import 'package:pneumonia_project/custom/custom_title_diagnosis.dart';

class PatientDetails extends StatefulWidget {
  final String id;
  final String nama;
  final String tempatLahir;
  final String jenisKelamin;
  final String bmi;
  final String tinggiBadan;
  final String beratBadan;
  final String tanggalLahir;
  final String dokter;
  final bool isHistory;

  const PatientDetails({
    super.key,
    required this.isHistory,
    required this.id,
    required this.nama,
    required this.tempatLahir,
    required this.jenisKelamin,
    required this.bmi,
    required this.tinggiBadan,
    required this.beratBadan,
    required this.tanggalLahir,
    required this.dokter,
  });

  @override
  State<PatientDetails> createState() => PatientDetailsState();
}

class PatientDetailsState extends State<PatientDetails> {
  // controller input
  final TextEditingController suhuController = TextEditingController();
  final TextEditingController waktuController = TextEditingController();
  final TextEditingController nadiController = TextEditingController();
  final TextEditingController rrController = TextEditingController();
  final TextEditingController sistolikController = TextEditingController();
  final TextEditingController diastolikController = TextEditingController();
  final TextEditingController spo2Controller = TextEditingController();
  final TextEditingController komorbidController = TextEditingController();
  final TextEditingController alirOksigenController = TextEditingController();
  final TextEditingController antibiotikController = TextEditingController();
  final TextEditingController terapiPendukungController =
      TextEditingController();
  final TextEditingController terapiTanggalController = TextEditingController();

  Map<String, dynamic> getDiagnosisData() {
    return {
      'gejala': gejala,
      'suhu': double.tryParse(suhuController.text) ?? 36.8,
      'metode_pengukuran': _selectedMetodePengukuran,
      'waktu_pengukuran': waktuController.text,
      'nadi': int.tryParse(nadiController.text),
      'rr': int.tryParse(rrController.text),
      'sistolik': int.tryParse(sistolikController.text),
      'diastolik': int.tryParse(diastolikController.text),
      'spo2': int.tryParse(spo2Controller.text),
      'pola_napas': _selectedPolaNapas,
      'temuan_fisik': temuanFisik,
      'dahak': _selectedDahak,
      'status_merokok': _selectedPerokok,
      'menggunakan_oksigen': _oksigen,
      'alir_oksigen': double.tryParse(alirOksigenController.text),
      'perangkat': _selectedPerangkat,
      'dirawat_rs': _dirawatRS,
      'tanggal_terapi': terapiTanggalController.text,
      'terapi_pendukung': terapiPendukungController.text,
      'antibiotik': antibiotikController.text,
      'komorbid': komorbidController.text,
    };
  }

  // dropdown & checkbox
  String? _selectedMetodePengukuran;
  String? _selectedPolaNapas;
  String? _selectedDahak;
  String? _selectedPerokok;
  String? _selectedPerangkat;
  bool _oksigen = false;
  bool _dirawatRS = false;
  bool _showKetentuan = false;

  // list data statis
  final List<String> metodePengukuran = [
    'Aksila',
    'Oral',
    'Timpanik',
    'Rektal',
  ];
  final List<String> polaNapasItems = [
    'Normal',
    'Takipnea',
    'Bradipnea',
    'Cheyne-Stokes',
    'Kussmaul',
  ];
  final List<String> dahakItems = [
    'Tidak Ada',
    'Mukoid',
    'Purulen',
    'Bercampur Darah',
    'Kental',
    'Berbuih',
  ];
  final List<String> perokokItems = ['Tidak Merokok', 'Aktif', 'Bekas Perokok'];
  final List<String> perangkatItems = [
    'Nasal Cannula',
    'Simple Face Mask',
    'Non-Rebreathing Mask',
    'HFNC',
    'Ventilator',
  ];

  final Map<String, bool> gejala = {
    'Batuk': false,
    'Sesak Nafas': false,
    'Nyeri Dada': false,
    'Lemas': false,
    'Nyeri Pleuritik': false,
    'Hilang Nafsu Makan': false,
  };

  final Map<String, bool> temuanFisik = {
    'Wheezing/Ronki': false,
    'Cyanosis (Kebiruan)': false,
    'Retraksi Dinding Dada': false,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 24.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Informasi Pasien
        customFormfield("ID", widget.id, context),
        customFormfield("Nama", widget.nama, context),
        customFormfield("Tempat Lahir", widget.tempatLahir, context),
        Row(
          spacing: 80.w,
          children: [
            Expanded(child: customFormfield("BMI", widget.bmi, context)),
            Expanded(
              child: customFormfield(
                "Jenis Kelamin",
                widget.jenisKelamin,
                context,
              ),
            ),
          ],
        ),
        Row(
          spacing: 80.w,
          children: [
            Expanded(
              child: customFormfield(
                "Tinggi Badan",
                widget.tinggiBadan,
                context,
              ),
            ),
            Expanded(
              child: customFormfield("Berat Badan", widget.beratBadan, context),
            ),
          ],
        ),
        customFormfield("Tanggal Lahir", widget.tanggalLahir, context),
        customFormfield("Dokter", widget.dokter, context),

        if (!widget.isHistory) ...[
          SizedBox(height: 80.h),

          /// ================= GEJALA =================
          customTitleDiagnosis(
            context,
            'Subjektif - Gejala',
            'Centang gejala yang dialami pasien',
          ),
          Wrap(
            spacing: 16.w,
            children: gejala.keys.map((label) {
              return FilterChip(
                label: Text(label),
                selected: gejala[label]!,
                onSelected: (val) => setState(() => gejala[label] = val),
              );
            }).toList(),
          ),

          SizedBox(height: 80.h),

          /// ================= TANDA VITAL =================
          customTitleDiagnosis(
            context,
            'Objektif - Tanda Vital',
            'Isi tanda vital pasien',
          ),
          customFormfield(
            "Suhu (°C)",
            "",
            context,
            enableField: true,
            isNumber: true,
            controller: suhuController,
          ),
          Row(
            spacing: 80.w,
            children: [
              Expanded(
                child: CustomDropdown(
                  label: "Metode Pengukuran",
                  value: _selectedMetodePengukuran,
                  items: metodePengukuran,
                  onChanged: (val) =>
                      setState(() => _selectedMetodePengukuran = val),
                ),
              ),
              Expanded(
                child: DateFormField(
                  controller: waktuController,
                  label: 'Waktu Pengukuran',
                ),
              ),
            ],
          ),
          Row(
            spacing: 80.w,
            children: [
              Expanded(
                child: customFormfield(
                  "Nadi (HR)",
                  "",
                  context,
                  isNumber: true,
                  enableField: true,
                  controller: nadiController,
                ),
              ),
              Expanded(
                child: customFormfield(
                  "Frekuensi Nafas (RR)",
                  "",
                  context,
                  isNumber: true,
                  enableField: true,
                  controller: rrController,
                ),
              ),
            ],
          ),
          Row(
            spacing: 80.w,
            children: [
              Expanded(
                child: customFormfield(
                  "Sistolik (mmHg)",
                  "",
                  context,
                  isNumber: true,
                  enableField: true,
                  controller: sistolikController,
                ),
              ),
              Expanded(
                child: customFormfield(
                  "Diastolik (mmHg)",
                  "",
                  context,
                  isNumber: true,
                  enableField: true,
                  controller: diastolikController,
                ),
              ),
            ],
          ),
          customFormfield(
            "Saturasi O2 (%)",
            "",
            context,
            isNumber: true,
            enableField: true,
            controller: spo2Controller,
          ),

          SizedBox(height: 80.h),

          customTitleDiagnosis(
            context,
            'Sistem Pernapasan',
            'Temuan pemeriksaan fisik respirasi',
          ),
          CustomDropdown(
            label: "Pola Napas",
            value: _selectedPolaNapas,
            items: polaNapasItems,
            onChanged: (val) => setState(() => _selectedPolaNapas = val),
          ),
          Wrap(
            spacing: 16.w,
            children: temuanFisik.keys.map((label) {
              return FilterChip(
                label: Text(label),
                selected: temuanFisik[label]!,
                onSelected: (val) => setState(() => temuanFisik[label] = val),
              );
            }).toList(),
          ),
          Row(
            spacing: 80.w,
            children: [
              Expanded(
                child: CustomDropdown(
                  label: "Dahak",
                  value: _selectedDahak,
                  items: dahakItems,
                  onChanged: (val) => setState(() => _selectedDahak = val),
                ),
              ),
              Expanded(
                child: CustomDropdown(
                  label: "Status Merokok",
                  value: _selectedPerokok,
                  items: perokokItems,
                  onChanged: (val) => setState(() => _selectedPerokok = val),
                ),
              ),
            ],
          ),

          SizedBox(height: 80.h),

          /// ================= OKSIGENASI =================
          customTitleDiagnosis(
            context,
            'Oksigenasi',
            'Penggunaan oksigen dan perangkat',
          ),
          CustomCheckbox(
            value: _oksigen,
            label: "Sedang menggunakan oksigen",
            onChanged: (val) => setState(() => _oksigen = val),
          ),
          Row(
            spacing: 80.w,
            children: [
              Expanded(
                child: customFormfield(
                  "Alir O2 (L/menit)",
                  "",
                  context,
                  enableField: true,
                  controller: alirOksigenController,
                ),
              ),
              Expanded(
                child: CustomDropdown(
                  label: "Perangkat",
                  value: _selectedPerangkat,
                  items: perangkatItems,
                  onChanged: (val) => setState(() => _selectedPerangkat = val),
                ),
              ),
            ],
          ),

          SizedBox(height: 80.h),

          /// ================= RIWAYAT =================
          customTitleDiagnosis(context, 'Riwayat', 'Komorbid dan rawat RS'),
          customFormfield(
            "Penyakit/Komorbid",
            "",
            context,
            enableField: true,
            controller: komorbidController,
          ),
          CustomCheckbox(
            value: _dirawatRS,
            label: "Sedang/baru dirawat di RS",
            onChanged: (val) => setState(() => _dirawatRS = val),
          ),

          SizedBox(height: 80.h),

          /// ================= TERAPI =================
          customTitleDiagnosis(
            context,
            'Terapi & Rencana',
            'Rencana terapi dan waktu mulai',
          ),
          Row(
            spacing: 80.w,
            children: [
              Expanded(
                child: DateFormField(
                  label: "Tanggal Mulai Terapi",
                  controller: terapiTanggalController,
                ),
              ),
              Expanded(
                child: customFormfield(
                  "Antibiotik",
                  "",
                  context,
                  enableField: true,
                  controller: antibiotikController,
                ),
              ),
            ],
          ),
          customFormfield(
            "Terapi Pendukung",
            "",
            context,
            enableField: true,
            controller: terapiPendukungController,
          ),
        ],
      ],
    );
  }
}
