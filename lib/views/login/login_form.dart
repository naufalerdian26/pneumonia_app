// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/custom/theme_provider.dart';
import 'package:provider/provider.dart';
import '../../custom/custom_button.dart';
import '../../custom/custom_textfield.dart';
import '../../viewmodels/loginviewmodel/login_viewmodel.dart';

class LoginForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const LoginForm({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  bool password = true;

  @override
  Widget build(BuildContext context) {
    return Consumer2<LoginViewmodel, ThemeProvider>(
      builder: (_, loginviewmodel, themeViewmodel, _) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            padding: EdgeInsets.only(
              left: 0.05.sw,
              right: 0.05.sw,
              bottom: 0.1.sh,
              top: 0.05.sh,
            ),
            height: 0.5.sh,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: themeViewmodel.isDarkMode
                    ? [Colors.blue, Colors.black]
                    : [Colors.blue, Colors.white],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(100.r),
                topRight: Radius.circular(100.r),
              ),
            ),
            child: Form(
              key: widget.formKey,
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      text: "Masuk",
                      style: TextStyle(
                        fontSize: 80.sp,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.primary,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: "\nSilahkan masuk untuk melanjutkan",
                          style: TextStyle(
                            fontSize: 40.sp,
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  customTextEditing(
                    icon: Icons.email,
                    hint: "Email",
                    controller: widget.emailController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email tidak boleh kosong';
                      }
                      return null;
                    },
                    context: context,
                  ),
                  SizedBox(height: 20),
                  customTextEditing(
                    icon: Icons.lock,
                    hint: "Kata Sandi",
                    controller: widget.passwordController,
                    obscureText: password,
                    isPassword: () {
                      setState(() {
                        password = !password;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kata sandi tidak boleh kosong';
                      }
                      return null;
                    },
                    context: context,
                  ),
                  const Spacer(),
                  customButton(
                    text: "Masuk",
                    loadingColor: Theme.of(context).colorScheme.primary,
                    isLoading: loginviewmodel.isLoading,
                    height: 130.h,
                    onPressed: () async {
                      final email = widget.emailController.text.trim();
                      final password = widget.passwordController.text;

                      final success = await loginviewmodel.login(
                        email,
                        password,
                      );

                      if (success) {
                        Navigator.pushReplacementNamed(
                          context,
                          '/bottomNavigation',
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Login gagal')),
                        );
                      }
                    },

                    context: context,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
