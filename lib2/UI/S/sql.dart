import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io';
class SqlDb{

  static Database? _db;

  Future<Database?> get db async{

  if(_db == null){

    _db = await intialDatabase();
    return _db;
  }

  else{
    return _db;
  }

  }

  intialDatabase()async{
    String databasepath = await getDatabasesPath();
    String path = join(databasepath,"TStocks.db");
    Database mydb = await openDatabase(path,onCreate: onCreate,version: 4);
  }
  onCreate(Database db, int version) async {
    // إنشاء جدول Pos_TblSalesDtl
    await db.execute(
        '''
    CREATE TABLE Pos_TblSalesDtl (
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
    )
    '''
    );



  }


  readData(String sql)async{
   Database? mydb = await db;
   List<Map> response = await mydb!.rawQuery(sql);
   return response;
  }

  insertData(String sql)async{
    Database? mydb = await db;
    int response = await mydb!.rawInsert(sql);
    return response;
  }

  updateData(var sql)async{
    Database? mydb = await db;
    int response = await mydb!.rawUpdate(sql);
    return response;
  }

  deleteData(String sql)async{

    Database? mydb = await db;
    int response = await mydb!.rawDelete(sql);
    return response;
  }

  myDeletDatabase()async{

    String databasepath = await getDatabasesPath();
    String path = join(databasepath,"TStocks.db");
    await deleteDatabase(path);
  }


}