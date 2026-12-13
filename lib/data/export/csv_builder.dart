import 'package:user_feedback_app/data/models/feedback_entry.dart';

/// Builds the export CSV:
/// Device Owner | User Details | Bug/Issue | User Device | Description and Media Links
class CsvBuilder {
  CsvBuilder._();

  static const headers = <String>[
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description and Media Links',
  ];

  static String build(List<FeedbackEntry> entries) {
    final rows = <List<String>>[headers, for (final e in entries) _row(e)];
    // UTF-8 BOM so Excel opens non-ASCII text correctly.
    return '\uFEFF${rows.map((r) => r.map(_escape).join(',')).join('\r\n')}\r\n';
  }

  static List<String> _row(FeedbackEntry e) {
    final links = e.media.isEmpty
        ? 'No media attached'
        : [for (var i = 0; i < e.media.length; i++) '${i + 1}. ${e.media[i].displayPath}']
            .join('\n');

    return [
      '${e.ownerName ?? 'Unknown'}\n${e.ownerEmail ?? ''}',
      'Name: ${e.userName}\nEmail: ${e.userEmail}\nContact: ${e.userContact}',
      '[${e.category}] ${e.issueTitle}',
      e.deviceInfo,
      '${e.description}\n\nMedia:\n$links',
    ];
  }

  static String _escape(String value) {
    // Neutralise spreadsheet formula injection (=, +, -, @ at the start of a cell).
    var v = value;
    if (v.isNotEmpty && '=+-@'.contains(v[0])) v = "'$v";
    final needsQuotes = v.contains(',') || v.contains('"') || v.contains('\n') || v.contains('\r');
    v = v.replaceAll('"', '""');
    return needsQuotes ? '"$v"' : v;
  }
}
