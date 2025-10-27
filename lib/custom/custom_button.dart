import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget customButton({
  required String text,
  required BuildContext context,
  VoidCallback? onPressed,
  Color? color,
  Color? textColor,
  Color? loadingColor,
  double? width,
  double? height,
  double? fontSize,
  double? borderRadius,
  IconData? icon,
  double? iconSize,
  bool? existIcon,
  FontWeight? fontWeight,
  String? image,
  Color? borderColor,
  MainAxisAlignment? mainAxisAlignment,
  bool? space,
  Widget? suffix,
  bool isLoading = false,
}) {
  return SizedBox(
    width: width ?? double.infinity,
    height: height ?? 110.h,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: color ?? Theme.of(context).colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 10.0),
        ),
        side: borderColor != null
            ? BorderSide(color: borderColor, width: 2.0)
            : BorderSide.none,
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              width: 50.w,
              height: 50.w,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color:
                    loadingColor ??
                    Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            )
          : Row(
              mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.center,
              children: [
                if (image != null)
                  Image.asset(image, height: 80.h, width: 80.w),
                if (icon != null && existIcon == true)
                  Icon(
                    icon,
                    size: iconSize ?? 56.sp,
                    color:
                        textColor ??
                        Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                if (existIcon == true) const SizedBox(width: 10),
                Text(
                  text,
                  style: TextStyle(
                    color: textColor ?? Theme.of(context).colorScheme.secondary,
                    fontSize: fontSize ?? 40.sp,
                    fontWeight: fontWeight ?? FontWeight.bold,
                  ),
                ),
                if (space != null) const Spacer(),
                suffix ?? const SizedBox.shrink(),
              ],
            ),
    ),
  );
}
