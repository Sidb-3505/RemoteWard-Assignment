import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';

/// Fingerprint / face / device PIN-pattern-password gate for sensitive actions.
class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Completes normally on success, throws [AppException] otherwise.
  Future<void> authenticateOwner() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        throw const AppException(
          'Set up a fingerprint or screen lock on this device to export data.',
        );
      }
      final ok = await _auth.authenticate(
        localizedReason: 'Verify it is you to export the feedback data',
        options: const AuthenticationOptions(
          biometricOnly: false, // allows PIN / pattern / password fallback
          stickyAuth: true,
        ),
      );
      if (!ok) throw const AppException('Authentication failed. Export cancelled.');
    } on PlatformException catch (e) {
      throw AppException(_messageFor(e.code));
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'NotEnrolled':
      case 'PasscodeNotSet':
        return 'No fingerprint or screen lock is set up on this device.';
      case 'LockedOut':
        return 'Too many attempts. Try again in a moment.';
      case 'PermanentlyLockedOut':
        return 'Biometrics are locked. Unlock your device with your PIN first.';
      default:
        return 'Could not verify your identity. Please try again.';
    }
  }
}
