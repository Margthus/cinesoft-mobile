import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

class StoragePermissionService {
  StoragePermissionService._();

  static Future<bool> hasStorageAccess() async {
    if (!Platform.isAndroid) return true;
    if (await Permission.manageExternalStorage.isGranted) return true;
    if (await Permission.storage.isGranted) return true;
    if (await Permission.videos.isGranted) return true;
    return false;
  }

  static Future<bool> requestStorageAccess() async {
    if (!Platform.isAndroid) return true;

    // Android 11+ (API 30+): MANAGE_EXTERNAL_STORAGE gives full direct file access
    // required for libmpv + automatic external .srt/.ass discovery.
    final manageStatus = await Permission.manageExternalStorage.request();
    if (manageStatus.isGranted) return true;

    // Fallback for Android 10 and below
    final storageStatus = await Permission.storage.request();
    if (storageStatus.isGranted) return true;

    final videoStatus = await Permission.videos.request();
    if (videoStatus.isGranted) return true;

    return false;
  }

  static Future<void> openSettings() => openAppSettings();
}
