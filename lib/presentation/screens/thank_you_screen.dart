import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/constants/app_dimens.dart';
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/theme/app_colors.dart';
import 'package:user_feedback_app/core/widgets/fade_slide_in.dart';
import 'package:user_feedback_app/presentation/feedback/bloc/feedback_form_bloc.dart';

class ThankYouScreen extends StatefulWidget {
  const ThankYouScreen({super.key});

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen> {
  int _remaining = AppStrings.thankYouRedirectSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) _redirect();
    });
  }

  /// Resets the draft, then returns to the User Details screen (first route).
  void _redirect() {
    _timer?.cancel();
    if (!mounted) return;
    context.read<FeedbackFormBloc>().add(const FormReset());
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.pagePadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (_, value, child) => Transform.scale(scale: value, child: child),
                  child: Container(
                    height: 128,
                    width: 128,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.successGradient,
                    ),
                    child: const Icon(Icons.check_rounded, size: 72, color: Colors.white),
                  ),
                ),
                const SizedBox(height: AppDimens.gapXL),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 300),
                  child: Text('Thank you!', style: theme.textTheme.headlineLarge),
                ),
                const SizedBox(height: AppDimens.gapS),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 450),
                  child: Text(
                    'Your feedback was submitted successfully.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(height: AppDimens.gapXL),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 600),
                  child: Column(
                    children: [
                      Text(
                        'Returning in ${_remaining.clamp(0, 99)}s…',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppDimens.gapS),
                      TextButton(
                        onPressed: _redirect,
                        child: const Text('Add another entry now'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
