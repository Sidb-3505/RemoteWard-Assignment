part of 'feedback_form_bloc.dart';

sealed class FeedbackFormEvent extends Equatable {
  const FeedbackFormEvent();
  @override
  List<Object?> get props => [];
}

class UserDetailsSubmitted extends FeedbackFormEvent {
  const UserDetailsSubmitted({required this.name, required this.email, required this.contact});
  final String name;
  final String email;
  final String contact;
  @override
  List<Object?> get props => [name, email, contact];
}

class IssueDetailsSubmitted extends FeedbackFormEvent {
  const IssueDetailsSubmitted({
    required this.title,
    required this.category,
    required this.description,
  });
  final String title;
  final String category;
  final String description;
  @override
  List<Object?> get props => [title, category, description];
}

class MediaPickRequested extends FeedbackFormEvent {
  const MediaPickRequested(this.option);
  final MediaPickOption option;
  @override
  List<Object?> get props => [option];
}

class MediaRemoved extends FeedbackFormEvent {
  const MediaRemoved(this.localPath);
  final String? localPath;
  @override
  List<Object?> get props => [localPath];
}

class FeedbackSubmitted extends FeedbackFormEvent {
  const FeedbackSubmitted();
}

class FormReset extends FeedbackFormEvent {
  const FormReset();
}
