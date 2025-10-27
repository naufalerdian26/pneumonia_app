import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginBackground extends StatelessWidget {
  const LoginBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        height: 0.6.sh,
        padding: EdgeInsets.symmetric(horizontal: 0.05.sw),
        child: Align(
          alignment: Alignment.centerLeft,
          child: RichText(
            text: TextSpan(
              text: "Selamat Datang",
              style: TextStyle(
                fontSize: 80.sp,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleMedium!.color,
                height: 1.5,
              ),
              children: [
                TextSpan(
                  text: "\nPneumonia Detection - Universitas Mataram",
                  style: TextStyle(
                    fontSize: 40.sp,
                    color: Theme.of(context).textTheme.bodyMedium!.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
