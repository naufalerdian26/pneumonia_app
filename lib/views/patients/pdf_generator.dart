import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:pneumonia_project/models/users/patient.dart';

import '../../viewmodels/homeviewmodel/home_viewmodel.dart';

class PdfGenerator extends ChangeNotifier {
  late Patient _patient;

  set patient(Patient patient) {
    _patient = patient;
    notifyListeners();
  }

  Patient get patient => _patient;

  DateTime parseDate(dynamic date) {
    if (date is DateTime) return date;
    if (date is String) return DateTime.parse(date);
    throw Exception('Invalid date format');
  }

  Future<Uint8List?> downloadImage(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) return response.bodyBytes;
    } catch (e) {
      debugPrint('Error downloading image: $e');
    }
    return null;
  }

  Future<Uint8List> generatePdf() async {
    final pdf = pw.Document();

    final baseUrl = HomeViewmodel.baseUrl.endsWith('/')
        ? HomeViewmodel.baseUrl
        : '${HomeViewmodel.baseUrl}/';

    final sortedExaminations = List.of(
      _patient.examinations,
    )..sort((a, b) => parseDate(b.createdAt).compareTo(parseDate(a.createdAt)));

    final examinationWidgets = await Future.wait(
      sortedExaminations.map((exam) async {
        pw.Widget? xrayImageWidget;

        if (exam.xrayImagePath.isNotEmpty) {
          final imageUrl = '$baseUrl${exam.xrayImagePath}';
          final imageBytes = await downloadImage(imageUrl);
          if (imageBytes != null) {
            final image = pw.MemoryImage(imageBytes);
            xrayImageWidget = pw.Center(
              child: pw.Image(
                image,
                width: 200,
                height: 200,
                fit: pw.BoxFit.contain,
              ),
            );
          } else {
            xrayImageWidget = pw.Center(
              child: pw.Container(
                height: 200,
                width: 200,
                color: PdfColors.grey300,
                child: pw.Center(
                  child: pw.Text(
                    'Gambar gagal dimuat',
                    style: pw.TextStyle(color: PdfColors.grey600),
                  ),
                ),
              ),
            );
          }
        }

        return pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 16),
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(10),
            color: PdfColors.grey50,
            boxShadow: [
              pw.BoxShadow(
                color: PdfColors.grey300,
                blurRadius: 3,
                offset: const PdfPoint(2, 2),
              ),
            ],
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Tanggal Pemeriksaan: ${DateFormat('dd MMMM yyyy').format(parseDate(exam.createdAt))}',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 14,
                  color: PdfColors.blue800,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Prediksi: ${exam.predictionResult}'),
              pw.Text(
                'Hasil Dokter: ${exam.doctorResult.isEmpty ? "-" : exam.doctorResult}',
              ),
              pw.Text('Akurasi: ${exam.accuracy}%'),
              pw.Text(
                'Rekomendasi: ${exam.treatmentRecommendation.isEmpty ? "-" : exam.treatmentRecommendation}',
              ),
              pw.Text(
                'Catatan Dokter: ${exam.doctorNote.isEmpty ? "-" : exam.doctorNote}',
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'Gejala:',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (exam.cough) pw.Bullet(text: 'Batuk'),
                  if (exam.shortnessOfBreath) pw.Bullet(text: 'Sesak Nafas'),
                  if (exam.chestPain) pw.Bullet(text: 'Nyeri Dada'),
                  if (exam.fatigue) pw.Bullet(text: 'Lemas'),
                ],
              ),
              if (xrayImageWidget != null) ...[
                pw.SizedBox(height: 15),
                pw.Text(
                  'Gambar Rontgen:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 5),
                xrayImageWidget,
              ],
            ],
          ),
        );
      }).toList(),
    );

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(margin: const pw.EdgeInsets.all(32)),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'Laporan Data Pasien',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue800,
              ),
            ),
          ),
          pw.SizedBox(height: 20),

          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(8),
              color: PdfColors.grey100,
            ),
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Informasi Pasien',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
                pw.Divider(height: 12, thickness: 2, color: PdfColors.blue900),
                pw.SizedBox(height: 8),
                pw.Table(
                  columnWidths: {
                    0: pw.FlexColumnWidth(3),
                    1: pw.FlexColumnWidth(7),
                  },
                  children: [
                    _buildTableRow('Nama', _patient.name),
                    _buildTableRow('Tempat Lahir', _patient.birthplace),
                    _buildTableRow(
                      'Tanggal Lahir',
                      DateFormat(
                        'dd MMMM yyyy',
                      ).format(parseDate(_patient.birthdate)),
                    ),
                    _buildTableRow('Jenis Kelamin', _patient.gender),
                    _buildTableRow('Tinggi Badan', '${_patient.height} cm'),
                    _buildTableRow('Berat Badan', '${_patient.weight} kg'),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 30),

          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(8),
              color: PdfColors.grey100,
            ),
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Informasi Dokter',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
                pw.Divider(height: 12, thickness: 2, color: PdfColors.blue900),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Nama Dokter: ${_patient.doctorName ?? '-'}',
                  style: pw.TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 30),

          pw.Text(
            'Riwayat Pemeriksaan',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.Divider(height: 12, thickness: 2, color: PdfColors.blue900),
          pw.SizedBox(height: 10),

          if (examinationWidgets.isEmpty)
            pw.Center(
              child: pw.Text(
                'Belum ada riwayat pemeriksaan.',
                style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
              ),
            )
          else
            ...examinationWidgets,
        ],
      ),
    );

    return pdf.save();
  }

  pw.TableRow _buildTableRow(String title, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 6),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue700,
            ),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 6),
          child: pw.Text(value),
        ),
      ],
    );
  }
}
