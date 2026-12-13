import 'package:flutter/material.dart';
import 'package:user_feedback_app/core/theme/app_colors.dart';

class AppSnackBar {
  AppSnackBar._();

  static void error(BuildContext context, String message) =>
      _show(context, message, Theme.of(context).colorScheme.error, Icons.error_outline);

  static void success(BuildContext context, String message) =>
      _show(context, message, AppColors.success, Icons.check_circle_outline);

  static void _show(BuildContext context, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
            ],
          ),
        ),
      );
  }
}
