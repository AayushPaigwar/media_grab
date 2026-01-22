import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionHelper {
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        // Android 13+
        final videos = await Permission.videos.request();
        final photos = await Permission.photos.request();
        final notifications = await Permission.notification.request();
        return videos.isGranted && photos.isGranted && notifications.isGranted;
      } else {
        // Android < 13
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    return true; // iOS usually handles this differently or needs addtl setup
  }
}
