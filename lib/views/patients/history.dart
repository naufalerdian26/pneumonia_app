import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pneumonia_project/custom/custom_text.dart';
import 'package:pneumonia_project/custom/custom_textfield.dart';
import 'package:pneumonia_project/views/patients/patient_details.dart';
import '../../viewmodels/patientviewmodel/patients_viewmodel.dart';
import '../../viewmodels/homeviewmodel/home_viewmodel.dart';

class History extends StatelessWidget {
  const History({super.key});

  String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final patientsVM = Provider.of<PatientsViewmodel>(context);

    final args = ModalRoute.of(context)?.settings.arguments;
    final patientId = args is String ? args : patientsVM.selectedPatient?.id;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (patientId != null &&
          (patientsVM.selectedPatient == null ||
              patientsVM.selectedPatient!.id != patientId)) {
        patientsVM.getHistory(patientId);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Biodata dan Riwayat",
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: patientsVM.isLoading
          ? const Center(child: CircularProgressIndicator())
          : patientsVM.selectedPatient == null
          ? const Center(child: Text("Pasien tidak ditemukan."))
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 80.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PatientDetails(
                    isHistory: true,
                    id: patientsVM.selectedPatient!.id,
                    nama: patientsVM.selectedPatient!.name,
                    tempatLahir: patientsVM.selectedPatient!.birthplace,
                    bmi: "${patientsVM.selectedPatient!.bmi}",
                    jenisKelamin: patientsVM.selectedPatient!.gender,
                    tinggiBadan: "${patientsVM.selectedPatient!.height} cm",
                    beratBadan: "${patientsVM.selectedPatient!.weight} kg",
                    tanggalLahir: patientsVM.selectedPatient!.birthdate,
                    dokter: patientsVM.selectedPatient!.doctorName ?? '-',
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    "Riwayat Pemeriksaan",
                    style: TextStyle(
                      fontSize: 40.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  if (patientsVM.selectedPatient!.examinations.isEmpty)
                    Center(
                      child: Text(
                        "Belum ada riwayat pemeriksaan.",
                        style: TextStyle(fontSize: 40.sp),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          patientsVM.selectedPatient!.examinations.length,
                      separatorBuilder: (_, _) => SizedBox(height: 28.h),
                      itemBuilder: (context, index) {
                        final exam =
                            patientsVM.selectedPatient!.examinations[index];
                        final date = exam.createdAt;

                        return Container(
                          padding: EdgeInsets.all(60.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.1),
                          ),
                          child: Column(
                            spacing: 18.h,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatDate(date.toLocal()),
                                style: TextStyle(
                                  fontSize: 44.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              if (exam.xrayImagePath.isNotEmpty) ...[
                                Text(
                                  "Gambar Rontgen",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 40.sp,
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                Builder(
                                  builder: (context) {
                                    final baseUrl =
                                        HomeViewmodel.baseUrl.endsWith('/')
                                        ? HomeViewmodel.baseUrl
                                        : '${HomeViewmodel.baseUrl}/';
                                    final imageUrl =
                                        '$baseUrl${exam.xrayImagePath}';
                                    return Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  color: Colors.grey[600],
                                                  size: 60.sp,
                                                ),
                                              ),
                                            );
                                          },
                                    );
                                  },
                                ),
                              ],
                              SizedBox(height: 64.h),
                              Row(
                                spacing: 32.w,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _buildField(
                                      "Suhu",
                                      "${exam.vitalSigns.temperature.toString()} °C (${exam.vitalSigns.tempMethod})",
                                      context,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildField(
                                      "Nadi (HR)",
                                      "${exam.vitalSigns.heartRate.toString()} /menit",
                                      context,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                spacing: 32.w,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _buildField(
                                      "RR",
                                      "${exam.vitalSigns.respRate.toString()} /menit",
                                      context,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildField(
                                      "Tekanan Darah",
                                      "${exam.vitalSigns.bpSystolic.toString()} / ${exam.vitalSigns.bpDiastolic.toString()} mmHg",
                                      context,
                                    ),
                                  ),
                                ],
                              ),
                              _buildField(
                                "SpO₂",
                                "${exam.vitalSigns.spo2.toString()}%",
                                context,
                              ),
                              _buildField(
                                "Oksigen",
                                "${exam.oxygenSupport.device.toString()} ${exam.oxygenSupport.flow.toString()} L/menit",
                                context,
                              ),
                              CustomText(text: "Gejala"),
                              Wrap(
                                spacing: 16.w,
                                runSpacing: 8.h,
                                children: [
                                  if (exam.cough) _buildChip("Batuk", context),
                                  if (exam.shortnessOfBreath)
                                    _buildChip("Sesak Nafas", context),
                                  if (exam.chestPain)
                                    _buildChip("Nyeri Dada", context),
                                  if (exam.fatigue)
                                    _buildChip("Lemas", context),
                                  if (exam.pleuriticPain)
                                    _buildChip("Nyeri Pleuritik", context),
                                  if (exam.lostAppetite)
                                    _buildChip("Hilang Nafsu Makan", context),
                                ],
                              ),

                              Row(
                                spacing: 32.w,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _buildField(
                                      "Pola Napas",
                                      exam.respiratoryExam.pattern,
                                      context,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildField(
                                      "Status Merokok",
                                      exam.smokingStatus,
                                      context,
                                    ),
                                  ),
                                ],
                              ),
                              _buildField(
                                "Jenis Dahak",
                                exam.sputumType,
                                context,
                              ),

                              _buildField(
                                "Temuan Fisik",
                                [
                                  if (exam.respiratoryExam.wheeze) "Wheeze",
                                  if (exam.respiratoryExam.chestRetraction)
                                    "Chest Retraction",
                                  if (exam.respiratoryExam.cyanosis) "Cyanosis",
                                ].join(", "),
                                context,
                              ),

                              _buildField(
                                "Komorbid",
                                exam.comorbidities ?? '-',
                                context,
                              ),

                              _buildField(
                                "Perawatan",
                                exam.recentHospitalization
                                    ? 'Sedang/baru dirawat'
                                    : 'Belum dirawat',
                                context,
                              ),
                              Row(
                                spacing: 32.w,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _buildField(
                                      "Mulai terapi",
                                      formatDate(exam.therapy.startedAt),
                                      context,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildField(
                                      "Antibiotik",
                                      exam.therapy.antibioticRegimen != null
                                          ? ''
                                          : '-',
                                      context,
                                    ),
                                  ),
                                ],
                              ),

                              Text(
                                "Pendukung",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 44.sp,
                                ),
                              ),
                              Text(
                                exam.therapy.supportive,
                                style: TextStyle(fontSize: 40.sp),
                              ),
                              Text(
                                "Ringkasan Klinis",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 44.sp,
                                ),
                              ),
                              Text(
                                exam.summary,
                                style: TextStyle(fontSize: 40.sp),
                              ),

                              _buildField(
                                "Hasil",
                                exam.predictionResult,
                                context,
                              ),
                              _buildField(
                                "Akurasi",
                                "${exam.accuracy.toStringAsFixed(2)}%",
                                context,
                              ),

                              if (exam.doctorNote.isNotEmpty) ...[
                                Text(
                                  "Catatan Dokter",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 44.sp,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  exam.doctorNote,
                                  style: TextStyle(fontSize: 40.sp),
                                ),
                              ],
                              if (exam.treatmentRecommendation.isNotEmpty) ...[
                                Text(
                                  "Rekomendasi AI",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 44.sp,
                                  ),
                                ),
                                Text(
                                  exam.treatmentRecommendation,
                                  style: TextStyle(fontSize: 40.sp),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildChip(String label, BuildContext context) {
    return Chip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 36.sp,
          color: Theme.of(context).colorScheme.surface,
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.primary,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildField(String label, String value, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(text: label),
        customTextEditing(enable: false, hint: value, context: context),
      ],
    );
  }
}
