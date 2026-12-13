import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';
import 'package:user_feedback_app/data/database/database_service.dart';
import 'package:user_feedback_app/data/models/feedback_entry.dart';
import 'package:user_feedback_app/data/models/media_item.dart';
import 'package:user_feedback_app/data/services/device_info_service.dart';
import 'package:user_feedback_app/data/services/media_store_service.dart';

class FeedbackRepository {
  FeedbackRepository(this._db, this._mediaStore, this._deviceInfo);

  final DatabaseService _db;
  final MediaStoreService _mediaStore;
  final DeviceInfoService _deviceInfo;

  /// 1) copies media to Downloads via MediaStore, 2) stores everything in SQLite.
  Future<int> submit({
    required String ownerUid,
    required String userName,
    required String userEmail,
    required String userContact,
    required String issueTitle,
    required String category,
    required String description,
    required List<MediaItem> media,
  }) async {
    final deviceInfo = await _deviceInfo.describe();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final savedMedia = <MediaItem>[];

    for (var i = 0; i < media.length; i++) {
      final item = media[i];
      final source = item.localPath;
      if (source == null) throw const AppException('A selected file is no longer available.');

      final ext = p.extension(source).isNotEmpty
          ? p.extension(source)
          : (item.type == MediaType.image ? '.jpg' : '.mp4');
      final fileName = 'FB_${stamp}_${i + 1}$ext';
      final mime = lookupMimeType(source) ??
          (item.type == MediaType.image ? 'image/jpeg' : 'video/mp4');

      final saved = await _mediaStore.saveToDownloads(
        sourcePath: source,
        fileName: fileName,
        mimeType: mime,
        subFolder: 'Media',
      );
      savedMedia.add(item.copyWith(
        fileName: fileName,
        uri: saved.uri,
        displayPath: saved.displayPath,
      ));
    }

    final entry = FeedbackEntry(
      ownerUid: ownerUid,
      userName: userName,
      userEmail: userEmail,
      userContact: userContact,
      issueTitle: issueTitle,
      category: category,
      description: description,
      deviceInfo: deviceInfo,
      createdAt: DateTime.now(),
    );
    return _db.insertFeedback(entry, savedMedia);
  }
}
