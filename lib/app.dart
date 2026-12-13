import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/di/injection.dart';
import 'package:user_feedback_app/core/router/app_router.dart';
import 'package:user_feedback_app/core/theme/app_theme.dart';
import 'package:user_feedback_app/presentation/auth/auth_gate.dart';
import 'package:user_feedback_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:user_feedback_app/presentation/export/bloc/export_bloc.dart';
import 'package:user_feedback_app/presentation/feedback/bloc/feedback_form_bloc.dart';

class FeedbackApp extends StatelessWidget {
  const FeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AuthBloc>()..add(const AuthStarted())),
        BlocProvider(create: (_) => getIt<FeedbackFormBloc>()),
        BlocProvider(create: (_) => getIt<ExportBloc>()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: const AuthGate(),
      ),
    );
  }
}
