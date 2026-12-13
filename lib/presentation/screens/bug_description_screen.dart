import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/constants/app_dimens.dart';
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/router/app_routes.dart';
import 'package:user_feedback_app/core/utils/validators.dart';
import 'package:user_feedback_app/core/widgets/app_text_field.dart';
import 'package:user_feedback_app/core/widgets/fade_slide_in.dart';
import 'package:user_feedback_app/core/widgets/primary_button.dart';
import 'package:user_feedback_app/core/widgets/step_header.dart';
import 'package:user_feedback_app/presentation/feedback/bloc/feedback_form_bloc.dart';

class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late String _category;

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackFormBloc>().state;
    _title = TextEditingController(text: draft.issueTitle);
    _description = TextEditingController(text: draft.description);
    _category = draft.category;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<FeedbackFormBloc>().add(IssueDetailsSubmitted(
          title: _title.text.trim(),
          category: _category,
          description: _description.text.trim(),
        ));
    Navigator.of(context).pushNamed(AppRoutes.media);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.pagePadding, 0, AppDimens.pagePadding, AppDimens.pagePadding,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FadeSlideIn(
                  child: StepHeader(
                    step: 2,
                    total: 3,
                    title: 'What went wrong?',
                    subtitle: 'Describe the bug or issue as clearly as you can.',
                  ),
                ),
                const SizedBox(height: AppDimens.gapL),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: AppTextField(
                    controller: _title,
                    label: 'Issue title',
                    icon: Icons.bug_report_outlined,
                    validator: Validators.issueTitle,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(height: AppDimens.gapS),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 160),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Category', style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppDimens.gapS),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final c in AppStrings.issueCategories)
                            ChoiceChip(
                              label: Text(c),
                              selected: _category == c,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _category == c ? scheme.primary : scheme.onSurface,
                              ),
                              onSelected: (_) => setState(() => _category = c),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.gapL),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 220),
                  child: AppTextField(
                    controller: _description,
                    label: 'Detailed description',
                    icon: Icons.notes_rounded,
                    validator: Validators.description,
                    minLines: 6,
                    maxLines: 10,
                    maxLength: 1000,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(height: AppDimens.gapL),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 280),
                  child: PrimaryButton(
                    label: 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _next,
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
