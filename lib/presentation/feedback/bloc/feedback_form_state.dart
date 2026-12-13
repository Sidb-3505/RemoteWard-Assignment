part of 'feedback_form_bloc.dart';

enum FormStatus { editing, picking, submitting, success, failure }

class FeedbackFormState extends Equatable {
  const FeedbackFormState({
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.issueTitle,
    required this.category,
    required this.description,
    required this.media,
    required this.status,
    this.errorMessage,
  });

  factory FeedbackFormState.initial() => FeedbackFormState(
        userName: '',
        userEmail: '',
        userContact: '',
        issueTitle: '',
        category: AppStrings.issueCategories.first,
        description: '',
        media: const [],
        status: FormStatus.editing,
      );

  final String userName;
  final String userEmail;
  final String userContact;
  final String issueTitle;
  final String category;
  final String description;
  final List<MediaItem> media;
  final FormStatus status;
  final String? errorMessage;

  /// NOTE: [errorMessage] is intentionally NOT carried over, so an error is
  /// only present on the single state in which it was emitted.
  FeedbackFormState copyWith({
    String? userName,
    String? userEmail,
    String? userContact,
    String? issueTitle,
    String? category,
    String? description,
    List<MediaItem>? media,
    FormStatus? status,
    String? errorMessage,
  }) =>
      FeedbackFormState(
        userName: userName ?? this.userName,
        userEmail: userEmail ?? this.userEmail,
        userContact: userContact ?? this.userContact,
        issueTitle: issueTitle ?? this.issueTitle,
        category: category ?? this.category,
        description: description ?? this.description,
        media: media ?? this.media,
        status: status ?? this.status,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        userName, userEmail, userContact, issueTitle, category,
        description, media, status, errorMessage,
      ];
}
