import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';
import 'package:user_feedback_app/data/repositories/export_repository.dart';
import 'package:user_feedback_app/data/services/biometric_service.dart';

part 'export_event.dart';
part 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc(this._biometric, this._repository) : super(const ExportState()) {
    on<ExportRequested>(_onRequested);
  }

  final BiometricService _biometric;
  final ExportRepository _repository;

  Future<void> _onRequested(ExportRequested event, Emitter<ExportState> emit) async {
    if (state.isBusy) return;
    try {
      emit(const ExportState(status: ExportStatus.authenticating));
      await _biometric.authenticateOwner();

      emit(const ExportState(status: ExportStatus.exporting));
      final result = await _repository.exportAll();

      emit(ExportState(
        status: ExportStatus.success,
        filePath: result.displayPath,
        exportedCount: result.count,
      ));
    } on AppException catch (e) {
      emit(ExportState(status: ExportStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(const ExportState(
        status: ExportStatus.failure,
        errorMessage: 'Export failed. Please try again.',
      ));
    }
  }
}
