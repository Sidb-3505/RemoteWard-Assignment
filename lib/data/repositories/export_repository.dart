import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';
import 'package:user_feedback_app/data/database/database_service.dart';
import 'package:user_feedback_app/data/export/csv_builder.dart';
import 'package:user_feedback_app/data/services/media_store_service.dart';

class ExportResult {
  const ExportResult({required this.displayPath, required this.count});
  final String displayPath;
  final int count;
}

class ExportRepository {
  ExportRepository(this._db, this._mediaStore);

  final DatabaseService _db;
  final MediaStoreService _mediaStore;

  Future<ExportResult> exportAll() async {
    final entries = await _db.getAllFeedback();
    if (entries.isEmpty) {
      throw const AppException('No feedback collected yet. Nothing to export.');
    }

    final csv = CsvBuilder.build(entries);
    final fileName =
        'feedback_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

    final tmpDir = await getTemporaryDirectory();
    final tmpFile = File(p.join(tmpDir.path, fileName));
    await tmpFile.writeAsString(csv, flush: true);

    try {
      final saved = await _mediaStore.saveToDownloads(
        sourcePath: tmpFile.path,
        fileName: fileName,
        mimeType: 'text/csv',
        subFolder: 'Exports',
      );
      return ExportResult(displayPath: saved.displayPath, count: entries.length);
    } finally {
      if (await tmpFile.exists()) await tmpFile.delete();
    }
  }
}
