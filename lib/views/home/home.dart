import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/models/disease/disease_data.dart';
import 'package:pneumonia_project/viewmodels/homeviewmodel/home_viewmodel.dart';
import 'package:pneumonia_project/views/home/disease_chart.dart';
import 'package:pneumonia_project/views/home/disease_symptom_chart.dart';
import 'package:pneumonia_project/views/home/user_container.dart';
import 'package:provider/provider.dart';
import 'package:pneumonia_project/custom/theme_provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewmodel = Provider.of<HomeViewmodel>(context, listen: false);
      viewmodel.fetchUserCounts();
      viewmodel.fetchSymptomCounts();
      viewmodel.fetchPredictionResults();
    });
  }

  String _mapSymptomKey(String key) {
    switch (key) {
      case 'fever':
        return 'Demam';
      case 'cough':
        return 'Batuk';
      case 'shortness_of_breath':
        return 'Sesak\nNafas';
      case 'chest_pain':
        return 'Nyeri\nDada';
      case 'fatigue':
        return 'Lemas';
      case 'pleuritic_pain':
        return 'Nyeri\nPleuritik';
      case 'loss_of_taste_or_smell':
        return 'Hilang\nNafsu\nMakan';
      case 'lost_appetite':
        return 'Hilang\nNafsu\nMakan';
      default:
        return key;
    }
  }

  String _capitalize(String text) {
    return text.isNotEmpty
        ? '${text[0].toUpperCase()}${text.substring(1).toLowerCase()}'
        : text;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<HomeViewmodel, ThemeProvider>(
      builder: (_, homeviewmodel, themeviewmodel, _) {
        final isDark = themeviewmodel.isDarkMode;

        final symptomData = homeviewmodel.symptomCounts.entries.map((entry) {
          return DiseaseData(_mapSymptomKey(entry.key), entry.value);
        }).toList();

        final predictionData = homeviewmodel.predictionResults.entries.map((
          entry,
        ) {
          return DiseaseData(_capitalize(entry.key), entry.value);
        }).toList();

        return Container(
          decoration: BoxDecoration(
            // gradient: LinearGradient(
            //   begin: Alignment.topCenter,
            //   end: Alignment.center,
            //   colors: isDark
            //       ? const [Colors.blue, Colors.black]
            //       : const [Colors.blue, Colors.white],
            // ),
            color: isDark ? Colors.black : Colors.white,
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Text(
                "Beranda",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 0.04.sh),
                  RichText(
                    text: TextSpan(
                      text: "Selamat Datang, ${homeviewmodel.userName}",
                      style: TextStyle(
                        fontSize: 60.sp,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: "\nPneumonia Detection - Universitas Mataram",
                          style: TextStyle(
                            fontSize: 40.sp,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 0.04.sh),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      homeviewmodel.role == "dokter"
                          ? Container(
                              padding: EdgeInsets.fromLTRB(
                                42.w,
                                42.h,
                                72.w,
                                42.h,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.1),

                                borderRadius: BorderRadius.circular(16.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 15,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Icon(
                                      Icons.coronavirus,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      size: 64.sp,
                                    ),
                                  ),

                                  SizedBox(width: 32.w),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Pasien Terdaftar',
                                          style: TextStyle(
                                            fontSize: 40.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          'Total pasien saat ini',
                                          style: TextStyle(
                                            fontSize: 32.sp,
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.color
                                                ?.withValues(alpha: 0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        homeviewmodel.patientCount.toString(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 72.sp,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: UserContainer(
                                    color: Colors.blue.shade700,
                                    icon: Icons.health_and_safety,
                                    count: homeviewmodel.doctorCount.toString(),
                                    label: 'Dokter',
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: UserContainer(
                                    color: Colors.teal.shade600,
                                    icon: Icons.group,
                                    count: homeviewmodel.staffCount.toString(),
                                    label: 'Staff',
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: UserContainer(
                                    color: Colors.indigo.shade600,
                                    icon: Icons.coronavirus,
                                    count: homeviewmodel.patientCount
                                        .toString(),
                                    label: 'Pasien',
                                  ),
                                ),
                              ],
                            ),
                    ],
                  ),
                  SizedBox(height: 0.02.sh),
                  Container(
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DiseaseSymptomChart(data: symptomData),
                  ),
                  SizedBox(height: 0.02.sh),
                  Container(
                    height: 0.32.sh,
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DiseaseChart(data: predictionData),
                  ),
                  SizedBox(height: 0.01.sh),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
