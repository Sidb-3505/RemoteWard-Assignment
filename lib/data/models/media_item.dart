import 'package:equatable/equatable.dart';

enum MediaType { image, video }

class MediaItem extends Equatable {
  const MediaItem({
    this.id,
    this.feedbackId,
    required this.fileName,
    required this.type,
    this.localPath,
    this.uri = '',
    this.displayPath = '',
  });

  final int? id;
  final int? feedbackId;
  final String fileName;
  final MediaType type;

  /// Temporary path returned by the picker (not persisted).
  final String? localPath;

  /// content:// (or file://) URI of the copy saved in Downloads.
  final String uri;

  /// Human readable relative path, e.g. Download/FeedbackApp/Media/FB_1.jpg
  final String displayPath;

  MediaItem copyWith({String? fileName, String? uri, String? displayPath}) => MediaItem(
        id: id,
        feedbackId: feedbackId,
        fileName: fileName ?? this.fileName,
        type: type,
        localPath: localPath,
        uri: uri ?? this.uri,
        displayPath: displayPath ?? this.displayPath,
      );

  Map<String, Object?> toMap({required int feedbackId}) => {
        'feedback_id': feedbackId,
        'file_name': fileName,
        'media_type': type.name,
        'uri': uri,
        'display_path': displayPath,
      };

  factory MediaItem.fromMap(Map<String, Object?> map) => MediaItem(
        id: map['id'] as int?,
        feedbackId: map['feedback_id'] as int?,
        fileName: map['file_name'] as String,
        type: MediaType.values.byName(map['media_type'] as String),
        uri: map['uri'] as String,
        displayPath: map['display_path'] as String,
      );

  @override
  List<Object?> get props => [id, feedbackId, fileName, type, localPath, uri, displayPath];
}
