import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:user_feedback_app/data/models/app_user.dart';
import 'package:user_feedback_app/data/models/feedback_entry.dart';
import 'package:user_feedback_app/data/models/media_item.dart';

class DbSchema {
  DbSchema._();
  static const name = 'feedback_app.db';
  static const version = 1;

  static const owners = 'device_owners';
  static const feedback = 'feedback';
  static const media = 'feedback_media';
}

/// The only class that talks to SQLite. Everything else goes through it.
class DatabaseService {
  Database? _instance;

  Future<Database> get _database async => _instance ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), DbSchema.name);
    return openDatabase(
      path,
      version: DbSchema.version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbSchema.owners} (
        uid TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        photo_url TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE ${DbSchema.feedback} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_uid TEXT NOT NULL,
        user_name TEXT NOT NULL,
        user_email TEXT NOT NULL,
        user_contact TEXT NOT NULL,
        issue_title TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        device_info TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (owner_uid) REFERENCES ${DbSchema.owners}(uid)
      )
    ''');
    await db.execute('''
      CREATE TABLE ${DbSchema.media} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        feedback_id INTEGER NOT NULL,
        file_name TEXT NOT NULL,
        media_type TEXT NOT NULL,
        uri TEXT NOT NULL,
        display_path TEXT NOT NULL,
        FOREIGN KEY (feedback_id) REFERENCES ${DbSchema.feedback}(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_media_feedback ON ${DbSchema.media}(feedback_id)',
    );
  }

  /// Update-then-insert (avoids REPLACE, which would break FK references).
  Future<void> upsertOwner(AppUser user) async {
    final db = await _database;
    final updated = await db.update(
      DbSchema.owners,
      {'name': user.name, 'email': user.email, 'photo_url': user.photoUrl},
      where: 'uid = ?',
      whereArgs: [user.uid],
    );
    if (updated == 0) {
      await db.insert(DbSchema.owners, {
        ...user.toMap(),
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  /// Inserts a feedback row and its media rows atomically.
  Future<int> insertFeedback(FeedbackEntry entry, List<MediaItem> media) async {
    final db = await _database;
    return db.transaction((txn) async {
      final id = await txn.insert(DbSchema.feedback, entry.toMap());
      for (final item in media) {
        await txn.insert(DbSchema.media, item.toMap(feedbackId: id));
      }
      return id;
    });
  }

  /// All feedback (oldest first) joined with the owner and its media.
  Future<List<FeedbackEntry>> getAllFeedback() async {
    final db = await _database;
    final rows = await db.rawQuery('''
      SELECT f.*, o.name AS owner_name, o.email AS owner_email
      FROM ${DbSchema.feedback} f
      LEFT JOIN ${DbSchema.owners} o ON o.uid = f.owner_uid
      ORDER BY f.created_at ASC
    ''');
    final mediaRows = await db.query(DbSchema.media, orderBy: 'id ASC');

    final byFeedback = <int, List<MediaItem>>{};
    for (final row in mediaRows) {
      final item = MediaItem.fromMap(row);
      (byFeedback[item.feedbackId!] ??= []).add(item);
    }

    return rows
        .map((r) => FeedbackEntry.fromMap(r, media: byFeedback[r['id'] as int] ?? const []))
        .toList();
  }
}
