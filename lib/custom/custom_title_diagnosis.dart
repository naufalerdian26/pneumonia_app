import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget customTitleDiagnosis(
  BuildContext context,
  String title,
  String subtitle,
) {
  final textTheme = Theme.of(context).textTheme;

  return Center(
    child: RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          TextSpan(
            text: '$title\n',
            style: TextStyle(
              fontSize: 56.sp,
              fontWeight: FontWeight.bold,
              color: textTheme.bodyLarge?.color, // warna utama teks sesuai tema
            ),
          ),
          TextSpan(
            text: '$subtitle\n',
            style: TextStyle(
              fontSize: 40.sp,
              color: textTheme.bodyMedium?.color?.withValues(
                alpha: 0.8,
              ), // sedikit lebih lembut
            ),
          ),
        ],
      ),
    ),
  );
}
