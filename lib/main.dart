import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:user_feedback_app/app.dart';
import 'package:user_feedback_app/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // uses android/app/google-services.json
  configureDependencies();
  runApp(const FeedbackApp());
}
