import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget customIcon({
  required IconData icon,
  required String label,
  Color? iconColor,
  VoidCallback? onPressed,
}) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 72.sp, color: iconColor ?? Colors.grey),
        tooltip: label,
      ),
      SizedBox(height: 4.h),
      Text(
        label,
        style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
