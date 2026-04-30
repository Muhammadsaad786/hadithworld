import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

/// Singleton wrapper around the bundled hadith SQLite database.
///
/// The database ships gzipped as an asset (`assets/db/hadiths.db.gz`) to keep
/// the APK small. On first launch we decompress it to the app documents
/// directory and build an FTS5 full-text index for fast search. Subsequent
/// launches reuse the extracted database.
class HadithDb {
  HadithDb._();
  static final HadithDb instance = HadithDb._();

  static const _assetPath = 'assets/db/hadiths.db.gz';
  static const _dbFileName = 'hadiths.db';
  static const _schemaVersion = 1;

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get db async => _db ?? (_opening ??= _open());

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, _dbFileName);
    final versionMarker = File(p.join(dir.path, '.hadith_db_version'));

    final extracted = File(dbPath);
    final needsExtract = !extracted.existsSync() ||
        !versionMarker.existsSync() ||
        versionMarker.readAsStringSync().trim() != '$_schemaVersion';

    if (needsExtract) {
      final bytes = await rootBundle.load(_assetPath);
      final gz = bytes.buffer.asUint8List();
      final raw = gzip.decode(gz);
      await extracted.writeAsBytes(raw, flush: true);
      await versionMarker.writeAsString('$_schemaVersion', flush: true);
    }

    final database = await openDatabase(dbPath, readOnly: false);

    // Ensure FTS index exists (built once on first launch, then reused).
    final fts = await database.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='hadiths_fts'");
    if (fts.isEmpty) {
      await database.execute('''
        CREATE VIRTUAL TABLE hadiths_fts USING fts5(
          text_en, text_ar,
          content='hadiths', content_rowid='id',
          tokenize='unicode61 remove_diacritics 2'
        )
      ''');
      await database.execute(
          "INSERT INTO hadiths_fts(rowid, text_en, text_ar) SELECT id, text_en, text_ar FROM hadiths");
      await database.execute("INSERT INTO hadiths_fts(hadiths_fts) VALUES('optimize')");
      await database.execute('''
        CREATE TRIGGER IF NOT EXISTS hadiths_ai AFTER INSERT ON hadiths BEGIN
          INSERT INTO hadiths_fts(rowid, text_en, text_ar) VALUES (new.id, new.text_en, new.text_ar);
        END
      ''');
    }

    _db = database;
    return database;
  }

  Future<List<Collection>> collections() async {
    final d = await db;
    final rows = await d.query('collections', orderBy: 'order_idx ASC');
    return rows.map(Collection.fromRow).toList();
  }

  Future<Collection?> collection(String slug) async {
    final d = await db;
    final rows = await d.query('collections', where: 'slug=?', whereArgs: [slug], limit: 1);
    return rows.isEmpty ? null : Collection.fromRow(rows.first);
  }

  Future<List<Book>> books(String collectionSlug) async {
    final d = await db;
    final rows = await d.query(
      'books',
      where: 'collection_slug=?',
      whereArgs: [collectionSlug],
      orderBy: 'book_number ASC',
    );
    return rows.map(Book.fromRow).toList();
  }

  Future<Book?> book(String collectionSlug, int bookNumber) async {
    final d = await db;
    final rows = await d.query(
      'books',
      where: 'collection_slug=? AND book_number=?',
      whereArgs: [collectionSlug, bookNumber],
      limit: 1,
    );
    return rows.isEmpty ? null : Book.fromRow(rows.first);
  }

  Future<List<Hadith>> hadithsInBook(String collectionSlug, int bookNumber) async {
    final d = await db;
    final rows = await d.query(
      'hadiths',
      where: 'collection_slug=? AND book_number=?',
      whereArgs: [collectionSlug, bookNumber],
      orderBy: 'hadith_number ASC',
    );
    return rows.map(Hadith.fromRow).toList();
  }

  Future<Hadith?> hadithById(int id) async {
    final d = await db;
    final rows = await d.query('hadiths', where: 'id=?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Hadith.fromRow(rows.first);
  }

  Future<Hadith?> hadith(String collectionSlug, int hadithNumber) async {
    final d = await db;
    final rows = await d.query(
      'hadiths',
      where: 'collection_slug=? AND hadith_number=?',
      whereArgs: [collectionSlug, hadithNumber],
      limit: 1,
    );
    return rows.isEmpty ? null : Hadith.fromRow(rows.first);
  }

  /// Returns a hadith whose id is deterministic for today's date — used for the
  /// "Hadith of the Day" feature so the card stays stable across app restarts.
  Future<Hadith?> hadithOfTheDay() async {
    final d = await db;
    final count = Sqflite.firstIntValue(
            await d.rawQuery('SELECT COUNT(*) FROM hadiths')) ??
        0;
    if (count == 0) return null;
    final today = DateTime.now();
    // Stable deterministic index from yyyymmdd
    final seed = today.year * 10000 + today.month * 100 + today.day;
    final index = (seed * 2654435761) % count;
    final rows = await d.query('hadiths', limit: 1, offset: index.toInt());
    if (rows.isEmpty) return null;
    return Hadith.fromRow(rows.first);
  }

  /// Full-text search across English and Arabic. `query` is the user input —
  /// we wrap each token with a trailing '*' to allow prefix matching (so
  /// "merc" matches "mercy", "merciful").
  Future<List<SearchHit>> search(
    String query, {
    String? collectionSlug,
    int limit = 80,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final cleaned = _escapeFtsQuery(trimmed);
    if (cleaned.isEmpty) return const [];

    final d = await db;
    final collFilter = collectionSlug == null ? '' : 'AND h.collection_slug = ?';
    final args = <Object?>[cleaned];
    if (collectionSlug != null) args.add(collectionSlug);
    args.add(limit);

    final rows = await d.rawQuery('''
      SELECT h.*,
             snippet(hadiths_fts, 0, '[[', ']]', ' … ', 12) AS snippet
      FROM hadiths_fts
      JOIN hadiths h ON h.id = hadiths_fts.rowid
      WHERE hadiths_fts MATCH ?
        $collFilter
      ORDER BY rank
      LIMIT ?
    ''', args);

    return rows.map((r) {
      final snippet = (r['snippet'] as String?) ?? '';
      return SearchHit(Hadith.fromRow(r), snippet);
    }).toList();
  }

  static final _ftsTokenExp = RegExp(r'[A-Za-z0-9\u0600-\u06FF]+');
  static String _escapeFtsQuery(String input) {
    final tokens = _ftsTokenExp.allMatches(input).map((m) => m.group(0)!).toList();
    if (tokens.isEmpty) return '';
    return tokens.map((t) => '"$t"*').join(' AND ');
  }

  Future<List<Hadith>> hadithsByIds(List<int> ids) async {
    if (ids.isEmpty) return const [];
    final d = await db;
    final placeholders = List.filled(ids.length, '?').join(',');
    final rows =
        await d.rawQuery('SELECT * FROM hadiths WHERE id IN ($placeholders)', ids);
    final hadiths = rows.map(Hadith.fromRow).toList();
    // Preserve original order
    final byId = {for (final h in hadiths) h.id: h};
    return [for (final id in ids) byId[id]].whereType<Hadith>().toList();
  }
}
