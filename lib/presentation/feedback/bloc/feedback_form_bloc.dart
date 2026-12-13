import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';
import 'package:user_feedback_app/data/models/media_item.dart';
import 'package:user_feedback_app/data/repositories/auth_repository.dart';
import 'package:user_feedback_app/data/repositories/feedback_repository.dart';
import 'package:user_feedback_app/data/services/media_picker_service.dart';

part 'feedback_form_event.dart';
part 'feedback_form_state.dart';

/// Holds the draft of ONE feedback entry across the 3 form screens.
class FeedbackFormBloc extends Bloc<FeedbackFormEvent, FeedbackFormState> {
  FeedbackFormBloc(this._feedbackRepository, this._authRepository, this._mediaPicker)
      : super(FeedbackFormState.initial()) {
    on<UserDetailsSubmitted>(_onUserDetails);
    on<IssueDetailsSubmitted>(_onIssueDetails);
    on<MediaPickRequested>(_onPick);
    on<MediaRemoved>(_onRemove);
    on<FeedbackSubmitted>(_onSubmit);
    on<FormReset>((_, emit) => emit(FeedbackFormState.initial()));
  }

  final FeedbackRepository _feedbackRepository;
  final AuthRepository _authRepository;
  final MediaPickerService _mediaPicker;

  void _onUserDetails(UserDetailsSubmitted e, Emitter<FeedbackFormState> emit) {
    emit(state.copyWith(userName: e.name, userEmail: e.email, userContact: e.contact));
  }

  void _onIssueDetails(IssueDetailsSubmitted e, Emitter<FeedbackFormState> emit) {
    emit(state.copyWith(issueTitle: e.title, category: e.category, description: e.description));
  }

  Future<void> _onPick(MediaPickRequested e, Emitter<FeedbackFormState> emit) async {
    emit(state.copyWith(status: FormStatus.picking));
    try {
      final picked = await _mediaPicker.pick(e.option);
      final existing = state.media.map((m) => m.localPath).toSet();
      final merged = [
        ...state.media,
        ...picked.where((m) => !existing.contains(m.localPath)),
      ].take(AppStrings.maxMediaItems).toList();
      emit(state.copyWith(status: FormStatus.editing, media: merged));
    } catch (_) {
      emit(state.copyWith(
        status: FormStatus.editing,
        errorMessage: 'Could not access the camera or gallery. Check app permissions.',
      ));
    }
  }

  void _onRemove(MediaRemoved e, Emitter<FeedbackFormState> emit) {
    emit(state.copyWith(
      media: state.media.where((m) => m.localPath != e.localPath).toList(),
    ));
  }

  Future<void> _onSubmit(FeedbackSubmitted e, Emitter<FeedbackFormState> emit) async {
    if (state.status == FormStatus.submitting) return;

    final owner = _authRepository.currentUser;
    if (owner == null) {
      emit(state.copyWith(
        status: FormStatus.failure,
        errorMessage: 'Session expired. Please sign in again.',
      ));
      return;
    }

    emit(state.copyWith(status: FormStatus.submitting));
    try {
      await _feedbackRepository.submit(
        ownerUid: owner.uid,
        userName: state.userName,
        userEmail: state.userEmail,
        userContact: state.userContact,
        issueTitle: state.issueTitle,
        category: state.category,
        description: state.description,
        media: state.media,
      );
      emit(state.copyWith(status: FormStatus.success));
    } on AppException catch (ex) {
      emit(state.copyWith(status: FormStatus.failure, errorMessage: ex.message));
    } catch (_) {
      emit(state.copyWith(
        status: FormStatus.failure,
        errorMessage: 'Could not save the feedback. Please try again.',
      ));
    }
  }
}
