import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../core/utils/network/sqlite_script.dart';
import 'package:path/path.dart' as p;

class SQLiteDbProvi extends ChangeNotifier {
  static final SQLiteDbProvi db = SQLiteDbProvi();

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
  Future<List<PosTblSalesDtlModel>> getDtlData(int serialId) async {
    final db = await database;
    final res = await db!.query(
      "Pos_TblSalesDtl",
      where: "serialIdSqlite = ?",
      whereArgs: [serialId],
    );

    return res.map((e) => PosTblSalesDtlModel.fromJson(e)).toList();

  }
  Future<void> deleteProduct(int itemId, int serialIdSqlite) async {
    final db = await database;

    // تنفيذ استعلام الحذف بناءً على itemId و serialIdSqlite
    await db!.delete(
      'Pos_TblSalesDtl',
      where: 'itemId = ? AND serialIdSqlite = ?',
      whereArgs: [itemId, serialIdSqlite],
    );

    print('تم حذف المنتج نهائيًا من قاعدة البيانات.');
  }




// دالة التعديل على المنتج باستخدام itemId
  Future<void> updateProduct(
      var itemId,
      var newItemPrice,
      var newQuantity,
      var newdiscvDtl,
      var newdiscPDtl,
      var newsalesDtlNote,
      ) async {
    final db = await database; // الاتصال بقاعدة البيانات

    // حساب الإجمالي بناءً على السعر والكمية بعد تطبيق الخصومات
    double totalPrice = newItemPrice * newQuantity;
    double netPrice = totalPrice - newdiscvDtl - (totalPrice * (newdiscPDtl / 100));

    // إنشاء نموذج جديد بالتغييرات التي سيتم تحديثها
    Map<String, dynamic> updatedData = {
      'itemPrice': newItemPrice, // تعديل السعر
      'quantity': newQuantity, // تعديل الكمية
      'discvDtl': newdiscvDtl, // تعديل خصم القيمة
      'discPDtl': newdiscPDtl, // تعديل خصم النسبة
      'salesDtlNote': newsalesDtlNote, // تعديل الملاحظات
      'totalPrice': totalPrice, // تحديث إجمالي السعر قبل الخصومات
      'netPrice': netPrice, // تحديث صافي السعر بعد الخصومات
    };

    // تنفيذ التحديث في قاعدة البيانات
    await db!.update(
      'Pos_TblSalesDtl', // اسم الجدول
      updatedData, // البيانات المعدلة
      where: 'itemId = ?', // شرط التعديل باستخدام itemId
      whereArgs: [itemId], // تمرير itemId لاختيار السجل
    );
  }


  Future<void> updateInvoice(var serialId, var newItemName, var newItemPrice, var newQuantity) async {
    final db = await database; // الاتصال بقاعدة البيانات

    // حساب الإجمالي بناءً على السعر والكمية
    double totalPrice = newItemPrice * newQuantity;

    // إنشاء نموذج جديد بالتغييرات التي سيتم تحديثها
    Map<String, dynamic> updatedData = {
      'dealerName': newItemName,  // تعديل اسم الصنف
      'docNetPrice': newItemPrice,  // تعديل السعر
      'discV': newQuantity,  // تعديل الكمية
    };

    // تنفيذ التحديث في قاعدة البيانات
    await db!.update(
      'Pos_TblSales',  // اسم الجدول
      updatedData,  // البيانات المعدلة
      where: 'serialId = ?',  // شرط التعديل باستخدام itemId
      whereArgs: [serialId],  // تمرير itemId لاختيار السجل
    );
  }


}