import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraPermission {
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

  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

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

  static Future<PermissionStatus> checkCameraPermissionStatus() async {
    return Permission.camera.status;
  }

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
