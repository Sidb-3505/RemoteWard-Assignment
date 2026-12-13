/// Domain-level exception carrying a message that is safe to show to the user.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class SignInCancelledException extends AppException {
  const SignInCancelledException() : super('Sign-in cancelled');
}
