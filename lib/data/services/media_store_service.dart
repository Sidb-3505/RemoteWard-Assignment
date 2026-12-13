import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';
import 'package:user_feedback_app/data/services/device_info_service.dart';

class SavedFile {
  const SavedFile({required this.uri, required this.displayPath});
  final String uri;
  final String displayPath;
}

/// Saves files to Downloads/FeedbackApp/<subFolder> using MediaStore (Android 10+).
/// On Android 9 and below it falls back to the public Downloads directory.
/// On iOS (no scoped storage) it saves to the app documents directory.
class MediaStoreService {
  MediaStoreService(this._deviceInfo);

  final DeviceInfoService _deviceInfo;
  static const _channel = MethodChannel('com.example.user_feedback_app/media_store');

  Future<SavedFile> saveToDownloads({
    required String sourcePath,
    required String fileName,
    required String mimeType,
    required String subFolder,
  }) async {
    try {
      if (Platform.isAndroid) {
        await _ensureLegacyStoragePermission();
        final result = await _channel.invokeMapMethod<String, String>('saveToDownloads', {
          'sourcePath': sourcePath,
          'fileName': fileName,
          'mimeType': mimeType,
          'subFolder': subFolder,
        });
        if (result == null) throw const AppException('Could not save the file.');
        return SavedFile(uri: result['uri']!, displayPath: result['path']!);
      }

      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, AppStrings.storageRoot, subFolder));
      await dir.create(recursive: true);
      final dest = await File(sourcePath).copy(p.join(dir.path, fileName));
      return SavedFile(uri: dest.uri.toString(), displayPath: dest.path);
    } on PlatformException catch (e) {
      throw AppException('Storage error: ${e.message ?? e.code}');
    }
  }

  /// Only Android 9 (API 28) and below need a runtime storage permission.
  Future<void> _ensureLegacyStoragePermission() async {
    final sdk = await _deviceInfo.androidSdkInt();
    if (sdk != null && sdk <= 28) {
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        throw const AppException('Storage permission is required to save files.');
      }
    }
  }
}
