import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraPermission {
  /// Minta izin akses galeri (menyesuaikan Android SDK)
  static Future<bool> requestGalleryPermission() async {
    if (Platform.isAndroid) {
      final sdkInt = await _getAndroidSdkInt();
      final status = sdkInt >= 33
          ? await Permission.photos.request()
          : await Permission.storage.request();
      return status.isGranted;
    } else {
      final status = await Permission.photos.request();
      return status.isGranted;
    }
  }

  /// Minta izin akses kamera
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Cek status izin galeri
  static Future<PermissionStatus> checkGalleryPermissionStatus() async {
    if (Platform.isAndroid) {
      final sdkInt = await _getAndroidSdkInt();
      return sdkInt >= 33
          ? Permission.photos.status
          : Permission.storage.status;
    } else {
      return Permission.photos.status;
    }
  }

  /// Cek status izin kamera
  static Future<PermissionStatus> checkCameraPermissionStatus() async {
    return Permission.camera.status;
  }

  /// Ambil versi SDK Android
  static Future<int> _getAndroidSdkInt() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    } catch (_) {
      return 0;
    }
  }
}
