import 'dart:io';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../custom/custom_button.dart';
import '../../models/users/patient.dart';
import '../../viewmodels/patientviewmodel/predicition_viewmodel.dart';
import 'patient_details.dart';

class Diagnosis extends StatefulWidget {
  final Patient patient;

  const Diagnosis({super.key, required this.patient});

  @override
  State<Diagnosis> createState() => _DiagnosisState();
}

class _DiagnosisState extends State<Diagnosis> {
  File? pickedImage;
  late PredictionViewmodel _vm;

  String mapSputumType(String value) {
    switch (value.toLowerCase()) {
      case 'tidak ada':
        return 'NONE';
      case 'mukoid':
        return 'MUCOID';
      case 'purulen':
        return 'PURULENT';
      case 'berdarah':
        return 'BLOOD_STREAKED';
      case 'berbusa':
        return 'FOAMY';
      case 'kental':
        return 'THICK';
      default:
        return 'NONE';
    }
  }

  String mapSmokingStatus(String value) {
    switch (value.toLowerCase()) {
      case 'tidak merokok':
        return 'NEVER';
      case 'pernah merokok':
        return 'FORMER';
      case 'sedang merokok':
        return 'CURRENT';
      case 'pasif':
        return 'PASSIVE';
      default:
        return 'UNKNOWN';
    }
  }

  String mapBreathingPattern(String value) {
    switch (value.toLowerCase()) {
      case 'normal':
        return 'NORMAL';
      case 'tachypnea':
        return 'TACHYPNEA';
      case 'bradypnea':
        return 'BRADYPNEA';
      case 'cheyne-stokes':
        return 'CHEYNE_STOKES';
      case 'kussmaul':
        return 'KUSSMAUL';
      case 'labored':
        return 'LABORED';
      case 'apnea':
        return 'APNEA';
      default:
        return 'UNKNOWN';
    }
  }

  final patientDetailsKey = GlobalKey<PatientDetailsState>();

  @override
  void initState() {
    super.initState();
    _vm = Provider.of<PredictionViewmodel>(context, listen: false);
    Future.microtask(() => _vm.reset());
  }

  Future<bool> _requestPermission(ImageSource source) async {
    Permission permission = source == ImageSource.camera
        ? Permission.camera
        : Permission.photos;
    var status = await permission.status;
    if (!status.isGranted) status = await permission.request();
    return status.isGranted;
  }

  Future<void> pickImage(ImageSource source) async {
    if (!await _requestPermission(source) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Izin akses ${source == ImageSource.camera ? "kamera" : "galeri"} ditolak',
          ),
        ),
      );
      return;
    }

    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) setState(() => pickedImage = File(pickedFile.path));
  }

  Future<void> scanSingleDocument() async {
    try {
      final images = await CunningDocumentScanner.getPictures(
        noOfPages: 1,
        isGalleryImportAllowed: false,
      );
      if (images != null && images.isNotEmpty) {
        setState(() => pickedImage = File(images.first));
      }
    } catch (e) {
      debugPrint('Terjadi kesalahan saat memindai dokumen: $e');
    }
  }

  void showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Pilih Sumber Gambar",
              style: TextStyle(fontSize: 36.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 24.h),
            ListTile(
              leading: Icon(Icons.photo_camera, size: 48.sp),
              title: Text("Kamera", style: TextStyle(fontSize: 36.sp)),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, size: 48.sp),
              title: Text("Galeri", style: TextStyle(fontSize: 36.sp)),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.scanner, size: 48.sp),
              title: Text(
                "Scan Dokumen X-Ray",
                style: TextStyle(fontSize: 36.sp),
              ),
              onTap: () {
                Navigator.pop(context);
                scanSingleDocument();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> handleDiagnose(PredictionViewmodel vm) async {
    if (pickedImage == null) {
      debugPrintStack(label: 'Gambar X-Ray belum dipilih');
    }
    final data = patientDetailsKey.currentState?.getDiagnosisData();
    if (data == null) return;

    await vm.sendPrediction(
      patientId: widget.patient.id,
      doctorId: widget.patient.doctorId ?? '',
      cough: data['gejala']['Batuk'] ?? false,
      shortnessOfBreath: data['gejala']['Sesak Nafas'] ?? false,
      chestPain: data['gejala']['Nyeri Dada'] ?? false,
      fatigue: data['gejala']['Lemas'] ?? false,
      pleuriticPain: data['gejala']['Nyeri Pleuritik'] ?? false,
      lostAppetite: data['gejala']['Hilang Nafsu Makan'] ?? false,
      xrayImage: pickedImage!,
      temperature: data['suhu'] ?? 36.8,
      tempMethod: (data['metode_pengukuran'] ?? 'Oral').toUpperCase(),
      measuredAt: DateTime.tryParse(data['waktu_pengukuran']) ?? DateTime.now(),
      respRate: data['rr'] ?? 18,
      heartRate: data['nadi'] ?? 80,
      bpSystolic: data['sistolik'] ?? 120,
      bpDiastolic: data['diastolik'] ?? 80,
      spo2: data['spo2'] ?? 98,
      pattern: mapBreathingPattern(data['pola_napas'] ?? 'Normal'),
      wheeze: data['temuan_fisik']['Wheezing/Ronki'] ?? false,
      cyanosis: data['temuan_fisik']['Cyanosis (Kebiruan)'] ?? false,
      chestRetraction: data['temuan_fisik']['Retraksi Dinding Dada'] ?? false,
      sputumType: mapSputumType(data['dahak'] ?? 'Tidak Ada'),
      smokingStatus: mapSmokingStatus(
        data['status_merokok'] ?? 'Tidak Merokok',
      ),
      onOxygen: data['menggunakan_oksigen'] ?? false,
      flow: (data['alir_oksigen'] ?? 0.0).toInt(),
      device: (data['perangkat'] ?? 'ROOM_AIR').toUpperCase(),
      recentHospitalization: data['dirawat_rs'] ?? false,
      therapyStart: DateTime.tryParse(data['tanggal_terapi']) ?? DateTime.now(),
      summary: 'Pemeriksaan awal untuk deteksi pneumonia.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;

    return Consumer<PredictionViewmodel>(
      builder: (context, vm, _) {
        return Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 80.h),
                    Center(
                      child: Text(
                        'Diagnosa Pasien',
                        style: TextStyle(
                          fontSize: 56.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),

                    PatientDetails(
                      key: patientDetailsKey,
                      isHistory: false,
                      id: patient.id,
                      nama: patient.name,
                      tempatLahir: patient.birthplace,
                      bmi: "${patient.bmi}",
                      jenisKelamin: patient.gender,
                      tinggiBadan: "${patient.height} cm",
                      beratBadan: "${patient.weight} kg",
                      tanggalLahir: patient.birthdate,
                      dokter: patient.doctorName ?? '-',
                    ),

                    SizedBox(height: 80.h),

                    Text(
                      "Hasil Rontgen",
                      style: TextStyle(
                        fontSize: 36.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    pickedImage == null
                        ? SizedBox(
                            height: 0.2.sh,
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: showImageSourceDialog,
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                side: BorderSide(width: 2, color: Colors.black),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.image_outlined, size: 120.sp),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Unggah / Scan Gambar',
                                    style: TextStyle(fontSize: 32.sp),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : GestureDetector(
                            onTap: showImageSourceDialog,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(width: 2),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  pickedImage!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),

                    SizedBox(height: 80.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: customButton(
                            text: "Batal",
                            context: context,
                            color: Colors.grey[300],
                            textColor: Colors.black,
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        const Spacer(),
                        Expanded(
                          child: customButton(
                            text: vm.isLoading ? "Proses" : "Diagnosa",
                            context: context,
                            color: Theme.of(context).colorScheme.primary,
                            textColor: Theme.of(context).colorScheme.onPrimary,
                            onPressed: vm.isLoading
                                ? null
                                : () {
                                    if (pickedImage == null) {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: Text("Gambar belum dipilih"),
                                          content: Text(
                                            "Silakan unggah atau scan gambar rontgen pasien terlebih dahulu.",
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: Text("OK"),
                                            ),
                                          ],
                                        ),
                                      );
                                    } else {
                                      handleDiagnose(vm);
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (vm.isLoading)
              Container(
                color: Colors.black.withValues(alpha: 0.3),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      },
    );
  }
}
