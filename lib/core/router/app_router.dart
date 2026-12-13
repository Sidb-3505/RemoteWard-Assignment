import 'package:flutter/material.dart';
import 'package:user_feedback_app/core/router/app_routes.dart';
import 'package:user_feedback_app/presentation/screens/bug_description_screen.dart';
import 'package:user_feedback_app/presentation/screens/media_collection_screen.dart';
import 'package:user_feedback_app/presentation/screens/thank_you_screen.dart';
import 'package:user_feedback_app/presentation/screens/user_details_screen.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.description:
        return _route(const BugDescriptionScreen(), settings);
      case AppRoutes.media:
        return _route(const MediaCollectionScreen(), settings);
      case AppRoutes.thankYou:
        return _route(const ThankYouScreen(), settings);
      default:
        return _route(const UserDetailsScreen(), settings);
    }
  }

  /// Shared fade + slide transition for a consistent, smooth feel.
  static PageRouteBuilder<T> _route<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
