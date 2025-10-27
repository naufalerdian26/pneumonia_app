import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBottomSheet {
  static void show({required BuildContext context, required Widget child}) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      enableDrag: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24.w,
          right: 24.w,
          top: 56.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 56.h,
        ),
        child: child,
      ),
    );
  }
}
