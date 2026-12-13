import 'package:equatable/equatable.dart';
import 'package:user_feedback_app/data/models/media_item.dart';

class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    this.id,
    required this.ownerUid,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.issueTitle,
    required this.category,
    required this.description,
    required this.deviceInfo,
    required this.createdAt,
    this.media = const [],
    this.ownerName,
    this.ownerEmail,
  });

  final int? id;
  final String ownerUid;
  final String userName;
  final String userEmail;
  final String userContact;
  final String issueTitle;
  final String category;
  final String description;
  final String deviceInfo;
  final DateTime createdAt;
  final List<MediaItem> media;

  /// Populated only when read back via a JOIN with device_owners.
  final String? ownerName;
  final String? ownerEmail;

  Map<String, Object?> toMap() => {
        'owner_uid': ownerUid,
        'user_name': userName,
        'user_email': userEmail,
        'user_contact': userContact,
        'issue_title': issueTitle,
        'category': category,
        'description': description,
        'device_info': deviceInfo,
        'created_at': createdAt.toIso8601String(),
      };

  factory FeedbackEntry.fromMap(
    Map<String, Object?> map, {
    List<MediaItem> media = const [],
  }) =>
      FeedbackEntry(
        id: map['id'] as int?,
        ownerUid: map['owner_uid'] as String,
        userName: map['user_name'] as String,
        userEmail: map['user_email'] as String,
        userContact: map['user_contact'] as String,
        issueTitle: map['issue_title'] as String,
        category: map['category'] as String,
        description: map['description'] as String,
        deviceInfo: map['device_info'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        ownerName: map['owner_name'] as String?,
        ownerEmail: map['owner_email'] as String?,
        media: media,
      );

  @override
  List<Object?> get props => [
        id, ownerUid, userName, userEmail, userContact, issueTitle,
        category, description, deviceInfo, createdAt, media, ownerName, ownerEmail,
      ];
}
