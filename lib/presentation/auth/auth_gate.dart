import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:user_feedback_app/presentation/screens/login_screen.dart';
import 'package:user_feedback_app/presentation/screens/user_details_screen.dart';

/// Chooses between login and the feedback flow purely from [AuthState].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        final Widget child = switch (state.status) {
          AuthStatus.unknown => const Scaffold(
              key: ValueKey('splash'),
              body: Center(child: CircularProgressIndicator()),
            ),
          AuthStatus.authenticated => const UserDetailsScreen(key: ValueKey('home')),
          _ => const LoginScreen(key: ValueKey('login')),
        };
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: child,
        );
      },
    );
  }
}
