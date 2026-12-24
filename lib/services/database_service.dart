import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/word.dart';

class DatabaseService {
  Database? _db;

  Future<Database> get database async {
    return _db ??= await openDatabase(
      join(await getDatabasesPath(), 'verbibox.db'),
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE words(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          english TEXT NOT NULL,
          meaning TEXT NOT NULL,
          type TEXT NOT NULL,
          example TEXT,
          isMemorized INTEGER NOT NULL
        )
      '''),
    );
  }

  Future<List<Word>> getWords() async {
    final db = await database;
    final rows = await db.query('words', orderBy: 'english COLLATE NOCASE ASC');
    return rows.map(Word.fromMap).toList();
  }

  Future<void> addWord(Word word) async {
    final db = await database;
    await db.insert('words', word.toMap());
  }

  Future<void> updateWord(Word word) async {
    final db = await database;
    await db.update(
      'words',
      word.toMap(),
      where: 'id = ?',
      whereArgs: [word.id],
    );
  }

  Future<void> deleteWord(int id) async {
    final db = await database;
    await db.delete('words', where: 'id = ?', whereArgs: [id]);
  }
}
