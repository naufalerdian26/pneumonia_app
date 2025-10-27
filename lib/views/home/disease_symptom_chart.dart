// file: views/home/disease_symptom_chart.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/models/disease/disease_data.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class DiseaseSymptomChart extends StatelessWidget {
  final List<DiseaseData> data;

  const DiseaseSymptomChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SfCartesianChart(
      title: ChartTitle(
        text: 'Jumlah Kasus Gejala',
        textStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 40.sp),
      ),
      primaryXAxis: CategoryAxis(),
      primaryYAxis: NumericAxis(title: AxisTitle(text: 'Jumlah')),
      tooltipBehavior: TooltipBehavior(
        enable: true,
        format: 'point.x : point.y kasus',
      ),
      legend: Legend(isVisible: false),
      series: <ColumnSeries>[
        ColumnSeries<DiseaseData, String>(
          dataSource: data,
          xValueMapper: (data, _) => data.kategori,
          yValueMapper: (data, _) => data.nilai,
          pointColorMapper: (data, index) {
            final List<Color> colors = [
              Colors.blue,
              Colors.red,
              Colors.green,
              Colors.orange,
              Colors.purple,
            ];
            return colors[index % colors.length];
          },
          dataLabelSettings: const DataLabelSettings(isVisible: true),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(8.r),
            topRight: Radius.circular(8.r),
          ),
        ),
      ],
    );
  }
}
