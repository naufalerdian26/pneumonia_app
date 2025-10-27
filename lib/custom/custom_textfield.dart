import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget customTextEditing({
  String? label,
  String? hint,
  IconData? icon,
  Color? iconColor,
  Color? onFocusColor,
  TextEditingController? controller,
  FormFieldValidator<String>? validator,
  InputBorder? border,
  Color? hintColor,
  Color? prefixIconColor,
  bool obscureText = false,
  VoidCallback? isPassword,
  bool? enable,
  TextInputType? keyboardType,
  required BuildContext context,
}) {
  return TextFormField(
    enabled: enable,
    controller: controller,
    obscureText: obscureText,
    keyboardType: keyboardType,
    style: TextStyle(fontSize: 40.sp),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 40.sp,
        color: hintColor ?? Theme.of(context).colorScheme.onSurface,
      ),
      prefixIcon: icon != null
          ? Icon(icon, color: iconColor ?? Colors.blue)
          : null,
      prefixIconColor: prefixIconColor,
      focusColor: Colors.blue,
      contentPadding: EdgeInsets.all(24.h),
      border:
          border ??
          const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue, width: 3.0),
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
          ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: onFocusColor ?? Colors.blue, width: 2.0),
        borderRadius: const BorderRadius.all(Radius.circular(10.0)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2.0),
        borderRadius: const BorderRadius.all(Radius.circular(10.0)),
      ),
      suffixIcon: isPassword != null
          ? IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.blue,
              ),
              onPressed: isPassword,
            )
          : null,
    ),
    validator: validator,
  );
}
