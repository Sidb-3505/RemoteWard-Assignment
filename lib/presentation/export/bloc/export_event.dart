part of 'export_bloc.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();
  @override
  List<Object?> get props => [];
}

class ExportRequested extends ExportEvent {
  const ExportRequested();
}
