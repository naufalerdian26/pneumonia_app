import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/models/disease/disease_data.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class DiseaseChart extends StatelessWidget {
  final List<DiseaseData> data;

  const DiseaseChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SfCircularChart(
      title: ChartTitle(
        text: 'Distribusi Penyakit',
        textStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 40.sp),
      ),
      legend: Legend(
        isVisible: true,
        position: LegendPosition.right,
        orientation: LegendItemOrientation.vertical,
        overflowMode: LegendItemOverflowMode.wrap,
        textStyle: TextStyle(
          fontSize: 32.sp,
          color: Colors.grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      tooltipBehavior: TooltipBehavior(
        enable: true,
        header: '',
        canShowMarker: false,
        format: 'point.x : point.y%',
        textStyle: TextStyle(color: Colors.white, fontSize: 40.sp),
        color: Colors.black87,
        elevation: 5,
        borderColor: Colors.white,
        borderWidth: 1,
      ),
      series: <CircularSeries>[
        PieSeries<DiseaseData, String>(
          dataSource: data,
          xValueMapper: (data, _) => data.kategori,
          yValueMapper: (data, _) => data.nilai,
          pointColorMapper: (data, _) {
            switch (data.kategori.toLowerCase()) {
              case 'covid':
                return Colors.redAccent;
              case 'virol':
                return Colors.orange;
              case 'bacterial':
                return Colors.blueAccent;
              case 'normal':
                return Colors.green;
              default:
                return Colors.grey;
            }
          },
          dataLabelSettings: DataLabelSettings(
            isVisible: true,
            textStyle: TextStyle(
              fontSize: 34.sp,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
