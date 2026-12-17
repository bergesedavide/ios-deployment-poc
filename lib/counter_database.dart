import 'package:sqflite/sqflite.dart';

/// Owns the SQLite counter schema and the operations used by the app.
class CounterDatabase {
  CounterDatabase({required String path, DatabaseFactory? factory})
      : _path = path,
        _factory = factory ?? databaseFactory;

  final String _path;
  final DatabaseFactory _factory;
  Future<Database>? _opening;

  Future<Database> get _database => _opening ??= _factory.openDatabase(
        _path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE counter '
              '(id INTEGER PRIMARY KEY, value INTEGER NOT NULL)',
            );
            await db.insert('counter', {'id': 1, 'value': 0});
          },
        ),
      );

  Future<int> readCount() async {
    final db = await _database;
    final rows = await db.query('counter', where: 'id = ?', whereArgs: [1]);
    return rows.single['value']! as int;
  }

  Future<int> increment() async {
    final db = await _database;
    return db.transaction((transaction) async {
      final rows = await transaction.query(
        'counter',
        where: 'id = ?',
        whereArgs: [1],
      );
      final next = (rows.single['value']! as int) + 1;
      await transaction.update(
        'counter',
        {'value': next},
        where: 'id = ?',
        whereArgs: [1],
      );
      return next;
    });
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    await (await opening).close();
    _opening = null;
  }
}
