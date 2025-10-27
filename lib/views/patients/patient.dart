// ignore_for_file: use_build_context_synchronously

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/custom/custom_icon.dart';
import 'package:pneumonia_project/models/users/examination.dart';
import 'package:pneumonia_project/views/patients/diagnosis.dart';
import 'package:pneumonia_project/views/patients/pdf_generator.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import 'package:pneumonia_project/custom/custom_bottom_sheet.dart';

import '../../custom/custom_alert_dialog.dart';
import '../../custom/custom_textfield.dart';
import '../../viewmodels/patientviewmodel/patients_viewmodel.dart';

class Patient extends StatefulWidget {
  const Patient({super.key});

  @override
  State<Patient> createState() => _PatientState();
}

class _PatientState extends State<Patient> {
  late TextEditingController _searchController;

  Timer? _debounce; // untuk menunda pencarian biar tidak terlalu sering

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();

    // Panggil fetch pertama kali setelah build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PatientsViewmodel>(context, listen: false).fetchPatients();
    });

    // Dengarkan perubahan teks di field pencarian
    _searchController.addListener(() {
      final query = _searchController.text.trim();

      if (_debounce?.isActive ?? false) _debounce!.cancel();

      _debounce = Timer(const Duration(milliseconds: 500), () async {
        final patientsVM = Provider.of<PatientsViewmodel>(
          context,
          listen: false,
        );
        await patientsVM.fetchPatients(search: query);
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          "Pasien",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Column(
          children: [
            customTextEditing(
              controller: _searchController,
              hint: "Cari pasien...",
              icon: Icons.search,
              iconColor: Theme.of(context).iconTheme.color,
              context: context,
            ),
            SizedBox(height: 56.h),
            Expanded(
              child: Consumer<PatientsViewmodel>(
                builder: (context, patientsVM, _) {
                  if (patientsVM.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final patients = patientsVM.patients;

                  if (patients.isEmpty) {
                    return Center(
                      child: Text(
                        "Tidak ada pasien ditemukan.",
                        style: TextStyle(fontSize: 30.sp, color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.separated(
                    separatorBuilder: (context, index) =>
                        SizedBox(height: 20.h),
                    itemCount: patients.length,
                    itemBuilder: (context, index) {
                      final patient = patients[index];
                      return Card.outlined(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.r),
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        child: ExpansionTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          collapsedShape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          tilePadding: EdgeInsets.symmetric(
                            horizontal: 64.w,
                            vertical: 16.h,
                          ),
                          childrenPadding: EdgeInsets.symmetric(
                            horizontal: 24.w,
                            vertical: 16.h,
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                patient.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 44.sp,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Usia : ${patient.getAge()} Tahun",
                                    style: TextStyle(
                                      fontSize: 32.sp,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Text(
                                      patient.doctorName ?? '-',
                                      style: TextStyle(
                                        fontSize: 28.sp,
                                        color: Colors.green,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          children: [
                            Container(
                              height: 4.h,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSecondaryContainer
                                  .withValues(alpha: 0.2),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                customIcon(
                                  iconColor: Colors.blue,
                                  onPressed: () {
                                    CustomBottomSheet.show(
                                      context: context,
                                      child: Diagnosis(patient: patient),
                                    );
                                  },
                                  icon: Icons.science,
                                  label: "Diagnosis",
                                ),

                                customIcon(
                                  iconColor: Colors.orange,
                                  icon: Icons.history,
                                  label: "Riwayat",
                                  onPressed: () {
                                    patientsVM.getHistory(patient.id);
                                    Navigator.pushNamed(
                                      context,
                                      "/history",
                                      arguments: patient,
                                    );
                                  },
                                ),
                                // Unduh PDF
                                customIcon(
                                  iconColor: Colors.green,
                                  onPressed: () async {
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (_) => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );

                                    try {
                                      final historyVM = PdfGenerator()
                                        ..patient = patient;
                                      final pdfBytes = await historyVM
                                          .generatePdf();
                                      await Printing.layoutPdf(
                                        onLayout: (format) => pdfBytes,
                                      );
                                    } catch (e) {
                                      debugPrint("Gagal mengunduh PDF: $e");
                                    } finally {
                                      if (mounted &&
                                          Navigator.canPop(context)) {
                                        Navigator.pop(context);
                                      }
                                    }
                                  },
                                  icon: Icons.download,
                                  label: "Unduh",
                                ),
                                // Hapus pasien
                                // customIcon(
                                //   iconColor: Colors.deepOrange,
                                //   onPressed: () {
                                //     showDialog(
                                //       context: context,
                                //       builder: (_) => CustomAlertDialog(
                                //         title: "Hapus Data",
                                //         subtitle:
                                //             "Tindakan ini akan menghapus data secara permanen. Lanjutkan?",
                                //         icon: Icons.delete_forever,
                                //         iconColor: Colors.deepOrange,
                                //         confirmText: "Hapus",
                                //         cancelText: "Batal",
                                //         onConfirm: () async {
                                //           await patientsVM.deletePatient(
                                //             patient.id,
                                //           );
                                //         },
                                //         onCancel: () {
                                //           Navigator.pop(context);
                                //         },
                                //       ),
                                //     );
                                //   },
                                //   icon: Icons.delete_forever,
                                //   label: "Hapus",
                                // ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
