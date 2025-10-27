// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:pneumonia_project/custom/custom_text.dart';
import 'package:pneumonia_project/viewmodels/homeviewmodel/home_viewmodel.dart';
import 'package:pneumonia_project/viewmodels/profileviewmodel/profile_viewmodel.dart';
import 'package:provider/provider.dart';

import '../../custom/custom_button.dart';
import 'package:pneumonia_project/custom/theme_provider.dart';
import '../../custom/custom_textfield.dart';
import '../patients/camera_permission.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  PermissionStatus galleryStatus = PermissionStatus.denied;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool password = true;

  Future<void> checkGalleryPermissionStatus() async {
    final status = await CameraPermission.checkGalleryPermissionStatus();
    setState(() {
      galleryStatus = status;
    });
  }

  @override
  void initState() {
    super.initState();
    checkGalleryPermissionStatus();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profil",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 64.sp,
          ),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: Consumer3<ThemeProvider, ProfileViewmodel, HomeViewmodel>(
        builder: (_, themeviewmodel, profileviewmodel, homeViewmodel, _) {
          return Padding(
            padding: EdgeInsets.all(56.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Akun",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 40.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    children: [
                      customButton(
                        icon: Icons.email_outlined,
                        existIcon: true,
                        text: "Email",
                        onPressed: () {},
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: Text(
                          homeViewmodel.email,
                          style: TextStyle(
                            fontSize: 36.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        context: context,
                      ),
                      Container(
                        height: 2,
                        margin: EdgeInsets.symmetric(horizontal: 56.w),
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      customButton(
                        icon: Icons.key_outlined,
                        existIcon: true,
                        text: "Role",
                        onPressed: () {},
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: Text(
                          homeViewmodel.role,
                          style: TextStyle(
                            fontSize: 36.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        context: context,
                      ),
                      Container(
                        height: 2,
                        margin: EdgeInsets.symmetric(horizontal: 56.w),
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      customButton(
                        icon: Icons.person_2_outlined,
                        existIcon: true,
                        text: "Nama",
                        onPressed: () {},
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: Text(
                          homeViewmodel.userName,
                          style: TextStyle(
                            fontSize: 36.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        context: context,
                      ),
                      Container(
                        height: 2,
                        margin: EdgeInsets.symmetric(horizontal: 56.w),
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      customButton(
                        icon: Icons.lock_outlined,
                        existIcon: true,
                        text: "Kata Sandi",
                        onPressed: () {
                          _nameController.text = homeViewmodel.userName;
                          _passwordController.clear();

                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(80.r),
                              ),
                            ),
                            builder: (context) {
                              bool obscurePassword = true; // state lokal

                              return StatefulBuilder(
                                builder: (context, setModalState) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: MediaQuery.of(
                                        context,
                                      ).viewInsets.bottom,
                                    ),
                                    child: SingleChildScrollView(
                                      child: Container(
                                        padding: EdgeInsets.only(
                                          left: 80.r,
                                          top: 80.r,
                                          right: 80.r,
                                          bottom: 160.r,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Center(
                                              child: Form(
                                                key: formKey,
                                                child: Column(
                                                  children: [
                                                    Container(
                                                      width: 100.w,
                                                      height: 12.h,
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[300],
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              2,
                                                            ),
                                                      ),
                                                    ),
                                                    SizedBox(height: 56.h),
                                                    Text(
                                                      "Perbarui Akun",
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleLarge
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 24.h),
                                            Text(
                                              "Ganti detail akun Anda yang ada di sini...",
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                            ),
                                            SizedBox(height: 24.h),
                                            CustomText(text: "Nama baru"),
                                            SizedBox(height: 8.h),
                                            customTextEditing(
                                              context: context,
                                              controller: _nameController,
                                            ),
                                            SizedBox(height: 16.h),
                                            CustomText(text: "Password baru"),
                                            SizedBox(height: 8.h),
                                            customTextEditing(
                                              context: context,
                                              controller: _passwordController,
                                              obscureText: obscurePassword,
                                              isPassword: () {
                                                setModalState(() {
                                                  obscurePassword =
                                                      !obscurePassword;
                                                });
                                              },
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Kata sandi tidak boleh kosong';
                                                }
                                                return null;
                                              },
                                            ),
                                            SizedBox(height: 80.h),
                                            customButton(
                                              text: "Perbarui",
                                              context: context,
                                              fontWeight: FontWeight.bold,
                                              isLoading:
                                                  profileviewmodel.isLoading,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                              textColor: Theme.of(
                                                context,
                                              ).colorScheme.onPrimary,
                                              onPressed: () async {
                                                FocusScope.of(
                                                  context,
                                                ).unfocus();

                                                if (_passwordController
                                                    .text
                                                    .isEmpty) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        "Kata sandi tidak boleh kosong",
                                                      ),
                                                    ),
                                                  );
                                                  return;
                                                }

                                                final success =
                                                    await profileviewmodel
                                                        .updateProfile(
                                                          name: _nameController
                                                              .text,
                                                          newPassword:
                                                              _passwordController
                                                                  .text,
                                                        );

                                                if (mounted) {
                                                  Navigator.pop(context);
                                                }

                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    title: Text(
                                                      success
                                                          ? "Berhasil"
                                                          : "Gagal",
                                                    ),
                                                    content: Text(
                                                      profileviewmodel.result ??
                                                          (success
                                                              ? "Profil berhasil diperbarui."
                                                              : "Gagal memperbarui profil."),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              context,
                                                            ),
                                                        child: const Text("OK"),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: Icon(Icons.arrow_forward_ios, size: 56.sp),
                        context: context,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  "Pengaturan",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 40.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    children: [
                      customButton(
                        icon: Icons.mode_night_outlined,
                        existIcon: true,
                        text: "Mode Gelap",
                        onPressed: () {},
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: themeviewmodel.isDarkMode,
                            onChanged: (value) {
                              themeviewmodel.toggleTheme(value);
                            },
                          ),
                        ),
                        context: context,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  "Aplikasi",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 40.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    children: [
                      customButton(
                        icon: Icons.photo_library_outlined,
                        existIcon: true,
                        text: "Izin Galeri",
                        onPressed: profileviewmodel.openAppSettingsHandler,
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: FutureBuilder<PermissionStatus>(
                          future:
                              CameraPermission.checkGalleryPermissionStatus(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const SizedBox.shrink();
                            }
                            if (snapshot.hasData) {
                              final status = snapshot.data!;
                              final color = status.isGranted
                                  ? Colors.green
                                  : Colors.red;
                              final text = status.isGranted
                                  ? "Diizinkan"
                                  : status.isPermanentlyDenied
                                  ? "Ditolak Permanen"
                                  : "Belum Diizinkan";
                              return Text(
                                text,
                                style: TextStyle(
                                  fontSize: 36.sp,
                                  color: color,
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            }
                            return Text(
                              "Error",
                              style: TextStyle(
                                fontSize: 36.sp,
                                color: Colors.red,
                              ),
                            );
                          },
                        ),
                        context: context,
                      ),
                      Container(
                        height: 2,
                        margin: EdgeInsets.symmetric(horizontal: 56.w),
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      customButton(
                        icon: Icons.photo_library_outlined,
                        existIcon: true,
                        text: "Izin Kamera",
                        onPressed: profileviewmodel.openAppSettingsHandler,
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: FutureBuilder<PermissionStatus>(
                          future:
                              CameraPermission.checkCameraPermissionStatus(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const SizedBox.shrink();
                            }
                            if (snapshot.hasData) {
                              final status = snapshot.data!;
                              final color = status.isGranted
                                  ? Colors.green
                                  : Colors.red;
                              final text = status.isGranted
                                  ? "Diizinkan"
                                  : status.isPermanentlyDenied
                                  ? "Ditolak Permanen"
                                  : "Belum Diizinkan";
                              return Text(
                                text,
                                style: TextStyle(
                                  fontSize: 36.sp,
                                  color: color,
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            }
                            return Text(
                              "Error",
                              style: TextStyle(
                                fontSize: 36.sp,
                                color: Colors.red,
                              ),
                            );
                          },
                        ),
                        context: context,
                      ),
                      Container(
                        height: 2,
                        margin: EdgeInsets.symmetric(horizontal: 56.w),
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      customButton(
                        icon: Icons.privacy_tip_outlined,
                        existIcon: true,
                        text: "Versi",
                        onPressed: () {},
                        color: Colors.transparent,
                        borderColor: Colors.transparent,
                        space: true,
                        suffix: Text(
                          "1.0.0",
                          style: TextStyle(fontSize: 40.sp),
                        ),
                        context: context,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 100.h),
                customButton(
                  text: "Keluar",
                  context: context,
                  onPressed: () async {
                    await profileviewmodel.logout()
                        ? Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          )
                        : ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Gagal Keluar")),
                          );
                  },
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                  textColor: Theme.of(context).colorScheme.onPrimary,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
