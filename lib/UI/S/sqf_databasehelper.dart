import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'sales.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          '''CREATE TABLE Pos_TblSalesDtl (
              serialId INTEGER,
              recId INTEGER,
              serialIdSqlite INTEGER,
              codeDtl TEXT,
              branchIdDtl INTEGER,
              barCode TEXT,
              itemId INTEGER,
              quantity NUMERIC,
              stockQuantity NUMERIC,
              unitId INTEGER,
              convParm NUMERIC,
              itemCost NUMERIC,
              itemPrice NUMERIC,
              itemCprice NUMERIC,
              totalCost NUMERIC,
              discPDtl NUMERIC,
              discvDtl NUMERIC,
              totDiscDtl NUMERIC,
              totAddDtl NUMERIC,
              netPrice NUMERIC,
              invDistDisc NUMERIC,
              invDistTotDisc NUMERIC,
              invDistTotAdd NUMERIC,
              priceID INTEGER,
              salesDtlNote TEXT,
              discPDtl2 NUMERIC,
              discPDtl3 NUMERIC,
              totAddDtl2 NUMERIC,
              totAddDtl3 NUMERIC,
              totalPrice NUMERIC,
              taxDtl1 NUMERIC,
              taxDtl2 NUMERIC,
              taxDtl3 NUMERIC,
              taxDtlval1 NUMERIC,
              taxDtlval2 NUMERIC,
              taxDtlval3 NUMERIC,
              itemName TEXT,
              unitName TEXT
          )''',
        );
      },
    );
  }

  Future<int> updateSalesDetail(Map<String, dynamic> row, int itemId) async {
    final db = await database;
    return await db.update(
      'Pos_TblSalesDtl', // اسم الجدول
      row,
      where: 'itemId = ?', // تصفية البيانات
      whereArgs: [itemId], // معرّف المن
    );
  }

  Future<Map<String, dynamic>?> getSaleBySerialId(int serialId) async {
    final db = await database;
    final result = await db.query(
      'Pos_TblSalesDtl',
      where: 'serialIdSqlite = ?',
      whereArgs: [serialId],
    );
    if (result.isNotEmpty) {
      return result.last;
    }
    return null;
  }
}
