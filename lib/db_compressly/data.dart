import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'db_compressly_entity.dart';
class DbCompressly {
  DbCompressly._();
  static final DbCompressly instance = DbCompressly._();
  static Database? _db;
  static const int _maxHistoryCount = 200;
  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }
  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'compressly.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE history (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        feature       TEXT    NOT NULL,
        input_path    TEXT    NOT NULL,
        output_path   TEXT    NOT NULL,
        thumbnail_path TEXT,
        created_at    TEXT    NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE custom_templates (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        name            TEXT    NOT NULL,
        description     TEXT,
        media_type      TEXT    NOT NULL,
        output_format   TEXT,
        quality_level   TEXT,
        width           INTEGER,
        height          INTEGER,
        resolution      TEXT,
        audio_bitrate   TEXT,
        target_size_kb  INTEGER,
        created_at      TEXT    NOT NULL
      )
    ''');
  }
  Future<void> insertHistory(HistoryEntity entity) async {
    final database = await db;
    await database.insert(
      'history',
      entity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _trimHistory(database);
  }
  Future<void> _trimHistory(Database database) async {
    final count = Sqflite.firstIntValue(
      await database.rawQuery('SELECT COUNT(*) FROM history'),
    )!;
    if (count > _maxHistoryCount) {
      final excess = count - _maxHistoryCount;
      await database.rawDelete('''
        DELETE FROM history WHERE id IN (
          SELECT id FROM history ORDER BY created_at ASC LIMIT ?
        )
      ''', [excess]);
    }
  }
  Future<List<HistoryEntity>> getAllHistory() async {
    final database = await db;
    final rows = await database.query(
      'history',
      orderBy: 'created_at DESC',
    );
    return rows.map(HistoryEntity.fromMap).toList();
  }
  Future<void> deleteHistory(int id) async {
    final database = await db;
    await database.delete('history', where: 'id = ?', whereArgs: [id]);
  }
  Future<void> clearAllHistory() async {
    final database = await db;
    await database.delete('history');
  }
  Future<int> insertTemplate(CustomTemplateEntity entity) async {
    final database = await db;
    return database.insert(
      'custom_templates',
      entity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<List<CustomTemplateEntity>> getAllTemplates() async {
    final database = await db;
    final rows = await database.query(
      'custom_templates',
      orderBy: 'created_at DESC',
    );
    return rows.map(CustomTemplateEntity.fromMap).toList();
  }
  Future<CustomTemplateEntity?> getTemplateById(int id) async {
    final database = await db;
    final rows = await database.query(
      'custom_templates',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CustomTemplateEntity.fromMap(rows.first);
  }
  Future<void> updateTemplate(CustomTemplateEntity entity) async {
    final database = await db;
    await database.update(
      'custom_templates',
      entity.toMap(),
      where: 'id = ?',
      whereArgs: [entity.id],
    );
  }
  Future<void> deleteTemplate(int id) async {
    final database = await db;
    await database.delete('custom_templates', where: 'id = ?', whereArgs: [id]);
  }
}
