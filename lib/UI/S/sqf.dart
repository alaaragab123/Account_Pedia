import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../core/utils/network/sqlite_script.dart';
import 'package:path/path.dart' as p;

class SQLiteDbProvid extends ChangeNotifier {
  static final SQLiteDbProvid db = SQLiteDbProvid();

  static Database? _database;

  Future<Database?> get database async {
    if (_database != null) return _database;
    _database = await initDB();
    return _database;
  }

  initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = p.join(documentsDirectory.path, "TStocks.db");
    return await openDatabase(path, version: 4, onOpen: (db) {},
        onCreate: (Database db, int version) async {
          for (var script in SqliteScript().createScripts) {
            await db.execute(script);
          }
        });
  }
  Future<List<PosTblSalesModel>> getHdrData() async {
    final db = await database;
    List<Map<String, dynamic>> results =
    await db!.rawQuery('SELECT * FROM Pos_TblSales');
    return results.map((e) => PosTblSalesModel.fromJson(e)).toList();
  }

  Future<void> deleteSale(int serialIdSqlite) async {
    final dbClient = await database;
    await dbClient!.delete(
      'Pos_TblSales', // استبدل هذا باسم جدول الفواتير الخاص بك
      where: 'serialIdSqlite = ?',
      whereArgs: [serialIdSqlite],
    );
  }
}