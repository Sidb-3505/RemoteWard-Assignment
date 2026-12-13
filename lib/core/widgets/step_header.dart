import 'package:flutter/material.dart';

/// Animated progress bar + title block shown at the top of each flow screen.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.step,
    required this.total,
    required this.title,
    required this.subtitle,
  });

  final int step;
  final int total;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(total, (i) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: i < step ? 1.0 : 0.0),
                  duration: Duration(milliseconds: 500 + i * 150),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, __) => Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: Color.lerp(scheme.outline, scheme.primary, value),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        Text(
          'STEP $step OF $total',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.primary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(subtitle, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
