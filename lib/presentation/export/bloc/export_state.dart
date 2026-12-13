part of 'export_bloc.dart';

enum ExportStatus { idle, authenticating, exporting, success, failure }

class ExportState extends Equatable {
  const ExportState({
    this.status = ExportStatus.idle,
    this.filePath,
    this.exportedCount = 0,
    this.errorMessage,
  });

  final ExportStatus status;
  final String? filePath;
  final int exportedCount;
  final String? errorMessage;

  bool get isBusy =>
      status == ExportStatus.authenticating || status == ExportStatus.exporting;

  @override
  List<Object?> get props => [status, filePath, exportedCount, errorMessage];
}
