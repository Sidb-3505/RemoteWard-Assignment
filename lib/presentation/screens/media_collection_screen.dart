import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/constants/app_dimens.dart';
import 'package:user_feedback_app/core/constants/app_strings.dart';
import 'package:user_feedback_app/core/router/app_routes.dart';
import 'package:user_feedback_app/core/theme/app_colors.dart';
import 'package:user_feedback_app/core/widgets/app_snackbar.dart';
import 'package:user_feedback_app/core/widgets/fade_slide_in.dart';
import 'package:user_feedback_app/core/widgets/primary_button.dart';
import 'package:user_feedback_app/core/widgets/step_header.dart';
import 'package:user_feedback_app/data/models/media_item.dart';
import 'package:user_feedback_app/data/services/media_picker_service.dart';
import 'package:user_feedback_app/presentation/feedback/bloc/feedback_form_bloc.dart';

class MediaCollectionScreen extends StatelessWidget {
  const MediaCollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackFormBloc, FeedbackFormState>(
      listenWhen: (p, c) => p.status != c.status || p.errorMessage != c.errorMessage,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          // Keep only the first route (User Details) underneath the Thank-You screen.
          Navigator.of(context)
              .pushNamedAndRemoveUntil(AppRoutes.thankYou, (route) => route.isFirst);
        } else if (state.errorMessage != null) {
          AppSnackBar.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        final theme = Theme.of(context);
        final busy = state.status == FormStatus.submitting;
        final picking = state.status == FormStatus.picking;
        final atLimit = state.media.length >= AppStrings.maxMediaItems;
        final canAdd = !busy && !picking && !atLimit;

        void pick(MediaPickOption o) =>
            context.read<FeedbackFormBloc>().add(MediaPickRequested(o));

        return PopScope(
          canPop: !busy,
          child: Scaffold(
            appBar: AppBar(),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FadeSlideIn(
                            child: StepHeader(
                              step: 3,
                              total: 3,
                              title: 'Add some context',
                              subtitle:
                                  'Attach screenshots, photos or a short video. This step is optional.',
                            ),
                          ),
                          const SizedBox(height: AppDimens.gapL),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 120),
                            child: GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.9,
                              children: [
                                _ActionTile(
                                  icon: Icons.photo_camera_outlined,
                                  label: 'Take photo',
                                  enabled: canAdd,
                                  onTap: () => pick(MediaPickOption.cameraPhoto),
                                ),
                                _ActionTile(
                                  icon: Icons.photo_library_outlined,
                                  label: 'Pick images',
                                  enabled: canAdd,
                                  onTap: () => pick(MediaPickOption.galleryImages),
                                ),
                                _ActionTile(
                                  icon: Icons.videocam_outlined,
                                  label: 'Record video',
                                  enabled: canAdd,
                                  onTap: () => pick(MediaPickOption.cameraVideo),
                                ),
                                _ActionTile(
                                  icon: Icons.video_library_outlined,
                                  label: 'Pick video',
                                  enabled: canAdd,
                                  onTap: () => pick(MediaPickOption.galleryVideo),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppDimens.gapL),
                          Row(
                            children: [
                              Text('Attachments', style: theme.textTheme.titleMedium),
                              const Spacer(),
                              if (picking)
                                const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              else
                                Text(
                                  '${state.media.length}/${AppStrings.maxMediaItems}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                            ],
                          ),
                          const SizedBox(height: AppDimens.gapM),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: state.media.isEmpty
                                ? const _EmptyAttachments()
                                : _AttachmentGrid(
                                    key: const ValueKey('grid'),
                                    items: state.media,
                                    enabled: !busy,
                                  ),
                          ),
                          const SizedBox(height: AppDimens.gapL),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppDimens.pagePadding),
                    child: PrimaryButton(
                      label: 'Submit feedback',
                      icon: Icons.send_rounded,
                      isLoading: busy,
                      onPressed: () =>
                          context.read<FeedbackFormBloc>().add(const FeedbackSubmitted()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.enabled,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          side: BorderSide(color: scheme.outline),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: scheme.primary, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    style: Theme.of(context).textTheme.labelLarge,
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

class _EmptyAttachments extends StatelessWidget {
  const _EmptyAttachments();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: const ValueKey('empty'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radius),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        children: [
          Icon(Icons.attach_file_rounded, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text('No attachments yet', style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _AttachmentGrid extends StatelessWidget {
  const _AttachmentGrid({super.key, required this.items, required this.enabled});

  final List<MediaItem> items;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemBuilder: (context, i) {
        final item = items[i];
        return FadeSlideIn(
          key: ValueKey(item.localPath),
          offset: 12,
          duration: const Duration(milliseconds: 350),
          child: _Thumbnail(
            item: item,
            enabled: enabled,
            onRemove: () =>
                context.read<FeedbackFormBloc>().add(MediaRemoved(item.localPath)),
          ),
        );
      },
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item, required this.onRemove, required this.enabled});

  final MediaItem item;
  final VoidCallback onRemove;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item.type == MediaType.image)
            Image.file(
              File(item.localPath!),
              fit: BoxFit.cover,
              cacheWidth: 360,
              errorBuilder: (_, __, ___) => Container(
                color: scheme.primaryContainer,
                child: Icon(Icons.broken_image_outlined, color: scheme.primary),
              ),
            )
          else
            Container(
              color: scheme.primaryContainer,
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_circle_fill_rounded, size: 34, color: scheme.primary),
                  const SizedBox(height: 4),
                  Text(
                    item.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: enabled ? onRemove : null,
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.scrim,
                child: Icon(Icons.close_rounded, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
