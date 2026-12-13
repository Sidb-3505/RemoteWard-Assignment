import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/constants/app_dimens.dart';
import 'package:user_feedback_app/core/router/app_routes.dart';
import 'package:user_feedback_app/core/theme/app_colors.dart';
import 'package:user_feedback_app/core/utils/validators.dart';
import 'package:user_feedback_app/core/widgets/app_snackbar.dart';
import 'package:user_feedback_app/core/widgets/app_text_field.dart';
import 'package:user_feedback_app/core/widgets/fade_slide_in.dart';
import 'package:user_feedback_app/core/widgets/primary_button.dart';
import 'package:user_feedback_app/core/widgets/step_header.dart';
import 'package:user_feedback_app/data/models/app_user.dart';
import 'package:user_feedback_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:user_feedback_app/presentation/export/bloc/export_bloc.dart';
import 'package:user_feedback_app/presentation/feedback/bloc/feedback_form_bloc.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _contact = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<FeedbackFormBloc>().add(UserDetailsSubmitted(
          name: _name.text.trim(),
          email: _email.text.trim(),
          contact: _contact.text.trim(),
        ));
    Navigator.of(context).pushNamed(AppRoutes.description);
  }

  void _clearForm() {
    _name.clear();
    _email.clear();
    _contact.clear();
    _formKey.currentState?.reset();
  }

  void _signOut() {
    context.read<FeedbackFormBloc>().add(const FormReset());
    context.read<AuthBloc>().add(const AuthSignOutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final owner = context.select((AuthBloc b) => b.state.user);

    return MultiBlocListener(
      listeners: [
        // After the Thank-You redirect the draft is reset -> clear the inputs.
        BlocListener<FeedbackFormBloc, FeedbackFormState>(
          listenWhen: (p, c) => p.userName.isNotEmpty && c.userName.isEmpty,
          listener: (_, __) => _clearForm(),
        ),
        BlocListener<ExportBloc, ExportState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            if (state.status == ExportStatus.success) {
              _showExportSuccess(context, state);
            } else if (state.status == ExportStatus.failure) {
              AppSnackBar.error(context, state.errorMessage ?? 'Export failed.');
            }
          },
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.pagePadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _OwnerBar(owner: owner, onSignOut: _signOut),
                  const SizedBox(height: AppDimens.gapXL),
                  const FadeSlideIn(
                    child: StepHeader(
                      step: 1,
                      total: 3,
                      title: 'Who is giving feedback?',
                      subtitle: 'Enter the details of the person reporting the issue.',
                    ),
                  ),
                  const SizedBox(height: AppDimens.gapL),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 100),
                    child: AppTextField(
                      controller: _name,
                      label: 'Full name',
                      icon: Icons.person_outline_rounded,
                      validator: Validators.name,
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                  const SizedBox(height: AppDimens.gapM),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 180),
                    child: AppTextField(
                      controller: _email,
                      label: 'Email address',
                      icon: Icons.alternate_email_rounded,
                      validator: Validators.email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                  const SizedBox(height: AppDimens.gapM),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 260),
                    child: AppTextField(
                      controller: _contact,
                      label: 'Contact number',
                      icon: Icons.phone_outlined,
                      validator: Validators.contact,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]')),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.gapXL),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 340),
                    child: PrimaryButton(
                      label: 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _next,
                    ),
                  ),
                  const SizedBox(height: AppDimens.gapM),
                  Center(
                    child: Text(
                      'Data stays on this device until you export it.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showExportSuccess(BuildContext context, ExportState state) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 48),
        title: const Text('Export complete'),
        content: Text(
          '${state.exportedCount} feedback entries saved to:\n${state.filePath}',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Done')),
        ],
      ),
    );
  }
}

class _OwnerBar extends StatelessWidget {
  const _OwnerBar({required this.owner, required this.onSignOut});

  final AppUser? owner;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photo = owner?.photoUrl;
    final initial = (owner?.name.isNotEmpty ?? false) ? owner!.name[0].toUpperCase() : '?';

    return FadeSlideIn(
      offset: 12,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: theme.colorScheme.primaryContainer,
            backgroundImage: photo != null ? NetworkImage(photo) : null,
            child: photo == null
                ? Text(initial, style: TextStyle(color: theme.colorScheme.primary))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Device owner', style: theme.textTheme.bodyMedium),
                Text(
                  owner?.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
          BlocBuilder<ExportBloc, ExportState>(
            builder: (context, state) {
              if (state.isBusy) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                );
              }
              return IconButton(
                tooltip: 'Export CSV',
                icon: const Icon(Icons.file_download_outlined),
                onPressed: () => context.read<ExportBloc>().add(const ExportRequested()),
              );
            },
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}
