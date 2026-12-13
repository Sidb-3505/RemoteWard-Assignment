class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');
  static final _phoneRegex = RegExp(r'^\+?[0-9 \-]{7,15}$');

  static String? name(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Please enter the name';
    if (t.length < 2) return 'Name is too short';
    return null;
  }

  static String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Please enter an email';
    if (!_emailRegex.hasMatch(t)) return 'Enter a valid email address';
    return null;
  }

  static String? contact(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Please enter a contact number';
    if (!_phoneRegex.hasMatch(t)) return 'Enter a valid phone number';
    return null;
  }

  static String? issueTitle(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Give the issue a short title';
    if (t.length < 4) return 'Title is too short';
    return null;
  }

  static String? description(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Please describe the issue';
    if (t.length < 10) return 'Add a little more detail (10+ characters)';
    return null;
  }
}
