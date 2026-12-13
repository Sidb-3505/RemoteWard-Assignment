import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/constants/app_dimens.dart';
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/theme/app_colors.dart';
import 'package:user_feedback_app/core/widgets/app_snackbar.dart';
import 'package:user_feedback_app/core/widgets/fade_slide_in.dart';
import 'package:user_feedback_app/presentation/auth/bloc/auth_bloc.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (p, c) => c.errorMessage != null && p.errorMessage != c.errorMessage,
      listener: (context, state) => AppSnackBar.error(context, state.errorMessage!),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: FadeSlideIn(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 88,
                              width: 88,
                              decoration: const BoxDecoration(
                                color: AppColors.heroOverlay,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.forum_rounded,
                                size: 42,
                                color: AppColors.onHero,
                              ),
                            ),
                            const SizedBox(height: AppDimens.gapL),
                            Text(
                              AppStrings.appName,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineLarge
                                  ?.copyWith(color: AppColors.onHero),
                            ),
                            const SizedBox(height: AppDimens.gapS),
                            Text(
                              'Capture bugs and ideas from your users,\nthen export them in one tap.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: AppColors.onHeroMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 250),
                offset: 48,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppDimens.pagePadding),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppDimens.radiusLarge),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppDimens.gapS),
                        Text('Welcome', style: theme.textTheme.headlineMedium),
                        const SizedBox(height: AppDimens.gapS),
                        Text(
                          'Sign in as the device owner to start collecting feedback.',
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: AppDimens.gapL),
                        BlocBuilder<AuthBloc, AuthState>(
                          buildWhen: (p, c) => p.status != c.status,
                          builder: (context, state) => _GoogleButton(
                            isLoading: state.status == AuthStatus.signingIn,
                            onPressed: () =>
                                context.read<AuthBloc>().add(const AuthSignInRequested()),
                          ),
                        ),
                        const SizedBox(height: AppDimens.gapM),
                        Text(
                          'Only the signed-in owner can collect and export feedback.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.onPressed, required this.isLoading});

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(backgroundColor: scheme.surface),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isLoading
            ? const SizedBox(
                key: ValueKey('loading'),
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : Row(
                key: const ValueKey('label'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 26,
                    width: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.primaryContainer,
                    ),
                    child: Text(
                      'G',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Continue with Google'),
                ],
              ),
      ),
    );
  }
}
