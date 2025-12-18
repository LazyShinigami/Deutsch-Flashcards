import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBService {
  static Database? _db;
  static String dbName = 'flashcards.db';
  static String tableName = 'words';

  // columns
  static const String colID = 'id';
  static const String colWord = 'word';
  static const String colMeaning = 'meaning';
  static const String colUsage = 'usage';
  static const String colCategory = 'category';
  static const String colPinned = 'pinned';

  // get database instance
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  // inititialize and create database if it doesn't exist
  static Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);
    print('DATABASE PATH: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            $colID INTEGER PRIMARY KEY AUTOINCREMENT,
            $colWord TEXT NOT NULL,
            $colMeaning TEXT NOT NULL,
            $colUsage TEXT NOT NULL,
            $colCategory TEXT NOT NULL,
            $colPinned TEXT
          )
        ''');
      },
    );
  }

  // background function to insert a row
  /// Insert row
  static Future<int> insertWord(Map<String, dynamic> data) async {
    final db = await database;

    var result = await db.insert(tableName, data);
    print('Insert Successful---------> $result');
    return result;
  }

  // read sqflite database and return the values
  static Future<List<Map<String, dynamic>>> getWords() async {
    final db = await database;

    var result = await db.query(tableName);
    print('Get Words from SQFLITE: $result');
    return result;
  }

  // read distinct categories from the database for initial display on the homepage
  static Future<List<String>> getDistinctCategories() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT DISTINCT $colCategory FROM $tableName
      WHERE $colCategory IS NOT NULL AND $colCategory != ''
    ''');

    return result.map((row) => row[colCategory].toString()).toList();
  }

  // get results from a specific category

  static Future<List<Map<String, dynamic>>> getRecordsByCategory(
    String category,
  ) async {
    final db = await database;

    final result = await db.query(
      tableName,
      where: "$colCategory = ?",
      whereArgs: [category],
    );

    return result; // List of maps representing each row
  }

  // delete a word by id
  static Future<int> deleteWord(int id) async {
    final db = await database;

    final result = await db.delete(
      tableName,
      where: '$colID = ?',
      whereArgs: [id],
    );

    print('Deleted word with id $id: $result');
    return result;
  }
  // backup sqflite database to cloud firestore

  // restore firestore backup and put the data in sqflite database
  static Future<int> addRecordToRestoredBackup({
    required String word,
    required String meaning,
    String usage = "",
    String category = "",
    bool pinned = false,
  }) async {
    final db = await database;

    final data = {
      colWord: word,
      colMeaning: meaning,
      colUsage: usage,
      colCategory: category,
      colPinned: pinned ? 1 : 0, // SQLite uses INTEGER for booleans
    };

    // Returns the auto-generated ID of the new row
    return await db.insert(
      tableName,
      data,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // delete all records from the database
  static Future<int> deleteAllRecords() async {
    final db = await database;

    final result = await db.delete(tableName);
    print('Deleted all records: $result');
    return result;
  }
}

class ExcelService {
  Future<void> importExcel(File excelFile) async {
    final bytes = excelFile.readAsBytesSync();
    final excel = Excel.decodeBytes(bytes);

    final sheet = excel.tables.keys.first;
    final rows = excel.tables[sheet]!.rows;

    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];

      if (row.isEmpty) continue;

      final word = row[0]?.value.toString() ?? '';
      final meaning = row[1]?.value.toString() ?? '';
      final usage = row[2]?.value.toString() ?? '';
      final category = row[3]?.value.toString() ?? '';

      await DBService.insertWord({
        DBService.colWord: word,
        DBService.colMeaning: meaning,
        DBService.colUsage: usage,
        DBService.colCategory: category,
        DBService.colPinned: '0',
      });
    }
  }
}
