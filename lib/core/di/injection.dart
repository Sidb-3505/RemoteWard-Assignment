import 'package:get_it/get_it.dart';
import 'package:user_feedback_app/data/database/database_service.dart';
import 'package:user_feedback_app/data/repositories/auth_repository.dart';
import 'package:user_feedback_app/data/repositories/export_repository.dart';
import 'package:user_feedback_app/data/repositories/feedback_repository.dart';
import 'package:user_feedback_app/data/services/auth_service.dart';
import 'package:user_feedback_app/data/services/biometric_service.dart';
import 'package:user_feedback_app/data/services/device_info_service.dart';
import 'package:user_feedback_app/data/services/media_picker_service.dart';
import 'package:user_feedback_app/data/services/media_store_service.dart';
import 'package:user_feedback_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:user_feedback_app/presentation/export/bloc/export_bloc.dart';
import 'package:user_feedback_app/presentation/feedback/bloc/feedback_form_bloc.dart';

final getIt = GetIt.instance;

/// Registers services -> repositories -> blocs (factories).
void configureDependencies() {
  // Services (singletons)
  getIt
    ..registerLazySingleton<DatabaseService>(DatabaseService.new)
    ..registerLazySingleton<AuthService>(AuthService.new)
    ..registerLazySingleton<BiometricService>(BiometricService.new)
    ..registerLazySingleton<DeviceInfoService>(DeviceInfoService.new)
    ..registerLazySingleton<MediaPickerService>(MediaPickerService.new)
    ..registerLazySingleton<MediaStoreService>(
      () => MediaStoreService(getIt<DeviceInfoService>()),
    );

  // Repositories
  getIt
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepository(getIt<AuthService>(), getIt<DatabaseService>()),
    )
    ..registerLazySingleton<FeedbackRepository>(
      () => FeedbackRepository(
        getIt<DatabaseService>(),
        getIt<MediaStoreService>(),
        getIt<DeviceInfoService>(),
      ),
    )
    ..registerLazySingleton<ExportRepository>(
      () => ExportRepository(getIt<DatabaseService>(), getIt<MediaStoreService>()),
    );

  // Blocs (a new instance per provider)
  getIt
    ..registerFactory<AuthBloc>(() => AuthBloc(getIt<AuthRepository>()))
    ..registerFactory<FeedbackFormBloc>(
      () => FeedbackFormBloc(
        getIt<FeedbackRepository>(),
        getIt<AuthRepository>(),
        getIt<MediaPickerService>(),
      ),
    )
    ..registerFactory<ExportBloc>(
      () => ExportBloc(getIt<BiometricService>(), getIt<ExportRepository>()),
    );
}
