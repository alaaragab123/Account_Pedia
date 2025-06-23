// ignore_for_file: depend_on_referenced_packages, duplicate_ignore, avoid_print, unused_element

import 'dart:async';
import 'dart:io';
// ignore: depend_on_referenced_packages
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pediaPOS/Data/API_Methods/dealers_data.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/fill_search_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/mg_tbldocs_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_prices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblbarcodedtl.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMony.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMonyDtl.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitem_units_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemprices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitems_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemstocks_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblunits_model.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/Data/Models/companyData_model.dart';
import 'package:pediaPOS/Data/Models/dealersBalance_model.dart';
import 'package:pediaPOS/Data/Models/userData_Model.dart';
import 'package:pediaPOS/Data/Provider/providergeneralstate.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/core/utils/functions/addToListItemInvoice.dart';
import 'package:pediaPOS/core/utils/network/serviceshandler.dart';
import 'package:pediaPOS/core/utils/network/sqlite_script.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../../Data/Models/Store.dart';
import '../../../Data/Models/unit_price.dart';
import '../../../Data/Models/units.dart';
import '../../../Globals/GlobalVariables.dart';
import 'cache_helper.dart';

class SQLiteDbProvider extends ChangeNotifier {
  static final SQLiteDbProvider db = SQLiteDbProvider();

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

  void setWaiting(ProviderGeneralState providerGeneralState) {
    providerGeneralState = ProviderGeneralState(waiting: true);
  }

  late ProviderGeneralState<List<SCTblItemsModel>> items =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<SCTblItemStocksModel>> itemsStocks =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<SCTblItemPricesModel>> itemsPrices =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<SCTblItemUnitsModel>> itemsUnits =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<PosTblDealersModel>> dealers =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<StoreModel>> stores=
  ProviderGeneralState(waiting: true);
       late ProviderGeneralState<List<PosTblDealersModel>> Banks =
      ProviderGeneralState(waiting: true);
             late ProviderGeneralState<List<CompanyModel>> companymodeldata =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<DealersBalanceModel>> dealersbalance =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<PosPricesModel>> prices =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<MGTblDocsModel>> docs =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<AgentModel>> agents =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<SCTblUnitsModel>> units =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<PosTblBarcodeDtl>> barcodes =
      ProviderGeneralState(waiting: true);
  DealersData data = DealersData();

  fillDataFromLocal(
    String companyID,
    String branchID,
    String userID,
  ) async {
    await fillMGTblDocs(companyID, branchID, userID);
    await fillPosTblDealers(companyID, branchID, userID);
    await fillSCTblItems(companyID, branchID, userID);
    await fillSCTblItemStocks(companyID, branchID, userID);
    await fillSCTblItemPrices(companyID, branchID, userID);
    await fillSCTblItemUnits(companyID, branchID, userID);
    await fillPosPrices(companyID, branchID, userID);
    await fillAgent();
    await fillUnits(companyID);
    await fillBarcodes(companyID);
    await fillDealersBalance(companyID, 1);
    await fillPosTblBanks(companyID, branchID, userID);
    await fillcomapnydata(companyID);
    // CompanyModel model = await user.getCompanyData(int.parse(companyID));
    // await SQLiteDbProvider.db.insertCompanyData(model);
    // print("Done");
  }

  fillMGTblDocs(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_MGTblDocs_select&Params=[ { \"NcompanyID\": \"$companyID\", \"NbranchID\": \"$branchID\", \"NuserID\": \"$userID\" } ]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM MG_TblDocs");

    List<MGTblDocsModel> listDocs = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var doc in response) {
        if (doc != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'MG_TblDocs',
            doc,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          MGTblDocsModel tblDocsModel = MGTblDocsModel.fromJson(doc);
          listDocs.add(tblDocsModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(docs);
    docs = ProviderGeneralState(data: listDocs, hasData: true);
    notifyListeners();
  }


  fillPosTblDealers(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_PosTblDealers_select&Params=[ { \"NcompanyID\": \"$companyID\", \"NbranchID\": \"$branchID\", \"NuserID\": \"$userID\" } ]&Constr=$conn",
    );

    print(response.toString());

    final db = await database;

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM Pos_TblDealers");

    List<PosTblDealersModel> listDealers = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var dealer in response) {
        if (dealer != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'Pos_TblDealers',
            dealer,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          PosTblDealersModel tblDealersModel = PosTblDealersModel.fromJson(dealer);
          listDealers.add(tblDealersModel);
          print(listDealers.toSet());
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(dealers);
    dealers = ProviderGeneralState(data: listDealers, hasData: true);
    notifyListeners();
  }

  fillPosTblStores(String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");

    // استدعاء API لجلب بيانات المخازن
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_getStores&Params=[ { \"NUserID\": \"$userID\" } ]&Constr=$conn",
    );

    print("Stores Response: $response");

    final db = await database;

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM Pos_TblStores");

    List<StoreModel> listStores = [];

    // بدء معاملة الإدخال
    await db.transaction((txn) async {
      for (var store in response) {
        if (store != null) {
          // إدخال البيانات في الجدول
          await txn.insert(
            'Pos_TblStores',
            store,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // تحويل إلى موديل وإضافته إلى القائمة
          StoreModel storeModel = StoreModel.fromJson(store);
          listStores.add(storeModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(stores);
    stores = ProviderGeneralState(data: listStores, hasData: true);
    notifyListeners();
  }


  fillPosTblBanks(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_GetBanks&Params=[ { \"NcompanyID\": \"$companyID\", \"NbranchID\": \"$branchID\", \"NuserID\": \"$userID\" } ]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM Banks");

    List<PosTblDealersModel> listBanks = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var dealer in response) {
        if (dealer != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'Banks',
            dealer,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          PosTblDealersModel tblDealersModel = PosTblDealersModel.fromJson(dealer);
          listBanks.add(tblDealersModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(Banks);
    Banks = ProviderGeneralState(data: listBanks, hasData: true);
    notifyListeners();
  }

     fillcomapnydata(String companyID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
        urlSuffix:
            "select?proName=API_getCompanyData&Params=[%20{%20%22NCompanyID%22:%20$companyID%20}%20]&Constr=$conn");
    CompanyModel companyModel = CompanyModel.fromJson(response[0]);
    final db = await database;
    await db!.rawDelete("DELETE FROM companydata");
    List<CompanyModel> listdatacom = [];
   await db.insert('companydata', companyModel.toMap());
    print("Data inserted");
    setWaiting(companymodeldata);
    companymodeldata = ProviderGeneralState(data: listdatacom, hasData: true);
    notifyListeners();
  }

  fillDealersBalance(String companyID, int dealerType) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=AccDealersBalanceSheet&Params=[ { \"NcompanyID\": \"$companyID\", \"NDealerType\": \"$dealerType\" }]&Constr=$conn",
    );

    final db = await database;

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM DealersBalance");

    List<DealersBalanceModel> balanceList = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var dealer in response) {
        if (dealer != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'DealersBalance',
            dealer,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          DealersBalanceModel model = DealersBalanceModel.fromJson(dealer);
          balanceList.add(model);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(dealersbalance);
    dealersbalance = ProviderGeneralState(data: balanceList, hasData: true);
    notifyListeners();
  }

//////////***////////////// */
  editDealersBalanceByIdFromServer(
      String companyID, int dealerType, String dealerCode) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
        urlSuffix:
            "select?proName=AccDealersBalanceSheet&Params=[  {    \"NcompanyID\" : \"$companyID\",    \"NDealerType\" : \"$dealerType\" ,    \"TDealerStart\" : \"$dealerCode\" ,    \"TDealerEnd\" : \"$dealerCode\"  }]&Constr=$conn");
   print(response);
   
      if (response.isNotEmpty) {
        await updateFieldById(response[0]['DealerID_'], response[0]['Balance']);
      }
    notifyListeners();
  }
  //updateFieldById();

  fillSCTblItems(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
        urlSuffix:
        "select?proName=API_SCTblItems_select&Params=[  {    \"NcompanyID\" : \"$companyID\",    \"NbranchID\" : \"$branchID\",    \"NuserID\" : \"$userID\"} ]&Constr=$conn");

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM SC_TblItems");

    List<SCTblItemsModel> listItem = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var item in response) {
        if (item != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'SC_TblItems',
            item,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          SCTblItemsModel tblItemsModel = SCTblItemsModel.fromJson(item);
          listItem.add(tblItemsModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(items);
    items = ProviderGeneralState(data: listItem, hasData: true);
    notifyListeners();
  }


////////////////******************/////////////////// */
  fillAgent() async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var userID = CacheHelper.getData(key: "User_ID");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_getAgentData&Params=[ { \"NUserID\": \"$userID\" } ]&Constr=$conn",
    );

    print(response.toString());

    final db = await database;

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM Pos_TblAgent");

    List<AgentModel> listAgents = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var agent in response) {
        if (agent != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'Pos_TblAgent',
            agent,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          AgentModel agentModel = AgentModel.fromJson(agent);
          listAgents.add(agentModel);
          // updateAgentBoxMoney(agentModel.stockBalance);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(agents);
    agents = ProviderGeneralState(data: listAgents, hasData: true);
    notifyListeners();
  }

////////////////******************/////////////////// */


  fillUnits(String companyID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_getUnits&Params=[%20{%20%22NCompanyID%22:%20$companyID%20}%20]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM SC_TblUnits");

    List<SCTblUnitsModel> listUnits = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var unit in response) {
        if (unit != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'SC_TblUnits',
            unit,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          SCTblUnitsModel unitsModel = SCTblUnitsModel.fromJson(unit);
          listUnits.add(unitsModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(units);
    units = ProviderGeneralState(data: listUnits, hasData: true);
    notifyListeners();
  }

  fillBarcodes(String companyID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_getBarcodes&Params=[ { \"NCompanyID\": $companyID } ]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM Pos_TblBarcodeDtl");

    List<PosTblBarcodeDtl> listBarcodes = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var barcode in response) {
        if (barcode != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'Pos_TblBarcodeDtl',
            barcode,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          PosTblBarcodeDtl barcodesModel = PosTblBarcodeDtl.fromJson(barcode);
          listBarcodes.add(barcodesModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(barcodes);
    barcodes = ProviderGeneralState(data: listBarcodes, hasData: true);
    notifyListeners();
  }


  fillSCTblItemStocks(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_SCTblItemStocks_select&Params=[ { \"NcompanyID\": \"$companyID\", \"NbranchID\": \"$branchID\", \"NuserID\": \"$userID\" } ]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM SC_TblItemStocks");

    List<SCTblItemStocksModel> listItemStocks = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var itemStock in response) {
        if (itemStock != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'SC_TblItemStocks',
            itemStock,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          SCTblItemStocksModel tblItemStocksModel =
          SCTblItemStocksModel.fromJson(itemStock);
          listItemStocks.add(tblItemStocksModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(itemsStocks);
    itemsStocks = ProviderGeneralState(data: listItemStocks, hasData: true);
    notifyListeners();
  }


  ////*****/*/*/*/*/*/*Here/*/*/*/*/*/*/*/*/*/ */
  Future<double> fillSCTblItemStocksById(int branchID, int itemId) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
        urlSuffix:
            "select?proName=API_GetItemBalance&Params=[  {   \"NbranchID\" : \"$branchID\",   \"NItemID\" : \"$itemId\"} ]&Constr=$conn");
    // final db = await database;
    //  print(response[0]);
    List<SCTblItemStocksModel> listItemStocks = [];
    response.forEach((itemStock) async {
      if (itemStock != null) {
        SCTblItemStocksModel tblItemStocksModel =
            SCTblItemStocksModel.fromJson(itemStock);
        //    print(tblItemStocksModel);
        listItemStocks.add(tblItemStocksModel);
        //   print(listItemStocks[0].currentStock);
        final db = await database;
        await db?.update(
          'SC_TblItemStocks',
          {'CurrentStock': listItemStocks[0].currentStock},
          where: 'itemId = ? AND BranshId = ?',
          whereArgs: [itemId, branchID],
        );
        notifyListeners();

        return response[0];

        //  await updateItemStock(itemId, branchID, listItemStocks[0].currentStock);
      }
    });
    setWaiting(itemsStocks);
    itemsStocks = ProviderGeneralState(data: listItemStocks, hasData: true);
    notifyListeners();

    return listItemStocks[0].currentStock;
  }

  Future<double> fillSCTblItemStocksOrderById(int branchID, int itemId) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
        urlSuffix:
        "select?proName=API_GetItemBalance&Params=[  {   \"NbranchID\" : \"$branchID\",   \"NItemID\" : \"$itemId\"} ]&Constr=$conn");
    // final db = await database;
    //  print(response[0]);
    List<SCTblItemStocksModel> listItemStocks = [];
    response.forEach((itemStock) async {
      if (itemStock != null) {
        SCTblItemStocksModel tblItemStocksModel =
        SCTblItemStocksModel.fromJson(itemStock);
        //    print(tblItemStocksModel);
        listItemStocks.add(tblItemStocksModel);
        //   print(listItemStocks[0].currentStock);

        notifyListeners();

        return response[0];

        //  await updateItemStock(itemId, branchID, listItemStocks[0].currentStock);
      }
    });
    setWaiting(itemsStocks);
    itemsStocks = ProviderGeneralState(data: listItemStocks, hasData: true);
    notifyListeners();

    return listItemStocks[0].currentStock??0;
  }

  fillSCTblItemPrices(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_SCTblItemPrices_select&Params=[ { \"NcompanyID\": \"$companyID\", \"NbranchID\": \"$branchID\", \"NuserID\": \"$userID\" } ]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM SC_TblItemPrices");

    List<SCTblItemPricesModel> listItemsPrices = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var itemPrice in response) {
        if (itemPrice != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'SC_TblItemPrices',
            itemPrice,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          SCTblItemPricesModel tblItemPricesModel =
          SCTblItemPricesModel.fromJson(itemPrice);
          listItemsPrices.add(tblItemPricesModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(itemsPrices);
    itemsPrices = ProviderGeneralState(data: listItemsPrices, hasData: true);
    notifyListeners();
  }


////////////////////////////////////////////////////////////////////
  Future<int> insertUserDataPerm(UserModel usermodel) async {
    final db = await database;
    int x = await db!.insert('UserPerm', usermodel.toMap());
    print("Data inserted");
    return x;
  }
  Future<int> insertCompanyData(CompanyModel companyModel) async {
    final db = await database;
        await db!.rawDelete("DELETE FROM companydata");

    int x = await db.insert('companydata', companyModel.toMap());
    print("Data inserted");
    return x;
  }

  insertDealersBalance(DealersBalanceModel dealersBalance) async {
    final db = await database;
    int x = await db!.insert(
      'DealersBalance',
      dealersBalance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print("Data inserted");
    return x;
  }

  Future<List<Map<String, dynamic>>> getAllDataperm() async {
    final db = await database;
    return await db!.query('UserPerm');
  }

  Future<void> clearUserPerm() async {
    final db = await database;
    await db!.delete('UserPerm');
  }

  Future<List<Map<String, dynamic>>> getAllCompanyData() async {
    final db = await database;
    return await db!.query('companydata');
  }

////////////////////////////////////////////////////////////////////////
  fillSCTblItemUnits(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_SCTblItemUnits_select&Params=[ { \"NcompanyID\": \"$companyID\", \"NbranchID\": \"$branchID\", \"NuserID\": \"$userID\" } ]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM SC_TblItem_Units");

    List<SCTblItemUnitsModel> listItemsUnits = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var itemUnit in response) {
        if (itemUnit != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'SC_TblItem_Units',
            itemUnit,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          SCTblItemUnitsModel tblItemUnitsModel =
          SCTblItemUnitsModel.fromJson(itemUnit);
          listItemsUnits.add(tblItemUnitsModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(itemsUnits);
    itemsUnits = ProviderGeneralState(data: listItemsUnits, hasData: true);
    notifyListeners();
  }


//////////////////////////////////////
  fillPosPrices(String companyID, String branchID, String userID) async {
    var conn = CacheHelper.getData(key: "Conn_str");
    var response = await ServicesHandler().getService(
      urlSuffix:
      "select?proName=API_PosPrices_select&Params=[ { \"NcompanyID\": \"$companyID\", \"NbranchID\": \"$branchID\", \"NuserID\": \"$userID\" } ]&Constr=$conn",
    );

    final db = await database;
    print(response.toString());

    // حذف جميع السجلات في الجدول قبل الإدخال
    await db!.rawDelete("DELETE FROM Pos_Prices");

    List<PosPricesModel> listPrices = [];

    // بدء المعاملة
    await db.transaction((txn) async {
      for (var price in response) {
        if (price != null) {
          // إدخال البيانات في قاعدة البيانات داخل المعاملة
          await txn.insert(
            'Pos_Prices',
            price,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // إضافة البيانات إلى القائمة بعد تحويلها إلى نموذج
          PosPricesModel pricesModel = PosPricesModel.fromJson(price);
          listPrices.add(pricesModel);
        }
      }
    });

    // تحديث الحالة في الواجهة
    setWaiting(prices);
    prices = ProviderGeneralState(data: listPrices, hasData: true);
    notifyListeners();
  }


///////////////////////////////////////////////////////////////////////////
  Future<List<SCTblItemsModel>> getAllItems() async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.query("SC_TblItems");
    return results.map((e) => SCTblItemsModel.fromMap(e)).toList();
  }

  Future<List<PosTblDealersModel>> getAllDealers() async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from Pos_TblDealers where DealerID is null or DealerID = 0;");
    return results.map((e) => PosTblDealersModel.fromJson(e)).toList();
  }

  Future<List<AgentModel>> getAgent() async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.query("Pos_TblAgent");
    return results.map((e) => AgentModel.fromJson(e)).toList();
  }

  // Future<List<SCTblItemsModel>> getItemByName(String item) async {
  //   final db = await database;
  //   List<Map<String, dynamic>> results = await db!
  //       // .query("SC_TblItems",where: 'ItemName like %?%',whereArgs: ['صف']);
  //       .rawQuery(
  //           "select * from SC_TblItems inner JOIN SC_TblItemStocks on SC_TblItems.ItemID = SC_TblItemStocks.ItemID where (ItemName like '%$item%' or ItemCode like '%$item%') AND CurrentStock > 0 ;");
  //   return results.map((e) => SCTblItemsModel.fromMap(e)).toList();
  // }

  Future<List<SCTblItemsModel>> getItemByName(String item) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!
        // .query("SC_TblItems",where: 'ItemName like %?%',whereArgs: ['صف']);
        .rawQuery(
            "select * from SC_TblItems , SC_TblItemStocks where SC_TblItems.ItemID = SC_TblItemStocks.ItemID AND (ItemName like '%$item%' or ItemCode like '%$item%') AND CurrentStock > 0 ;");
    return results.map((e) => SCTblItemsModel.fromMap(e)).toList();
  }

  Future<List<SCTblItemsModel>> getItemByNameOrder(String item) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!
    // .query("SC_TblItems",where: 'ItemName like %?%',whereArgs: ['صف']);
        .rawQuery(
        "select * from SC_TblItems where (ItemName like '%$item%' or ItemCode like '%$item%') ;");
    return results.map((e) => SCTblItemsModel.fromMap(e)).toList();
  }

  Future<List<PosTblDealersModel>> getDealerByName(String dealer) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from Pos_TblDealers where DealerName like '%$dealer%' or DealerCode like '%$dealer%';");
    return results.map((e) => PosTblDealersModel.fromJson(e)).toList();
  }


  Future<List<StoreModel>> getStoresByName(String store) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from Pos_TblStores where StoreName like '%$store%' or StoreCode like '%$store%';");
    return results.map((e) => StoreModel.fromJson(e)).toList();
  }

    Future<List<PosTblDealersModel>> getBankByName(String dealer) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from Banks where DealerName like '%$dealer%' or DealerCode like '%$dealer%';");
    return results.map((e) => PosTblDealersModel.fromJson(e)).toList();
  }

  ///////هنا
  Future<List<DealersBalanceModel>> getDealersBalanceByDealerId(
      int dealerId) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from DealersBalance where dealerID_ = '$dealerId' ;");
    return results.map((e) => DealersBalanceModel.fromJson(e)).toList();
  }
    Future<List<DealersBalanceModel>> getDealersBalanceByDealerName(
      String dealerName) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from DealersBalance where dealerName = '$dealerName' ;");
    return results.map((e) => DealersBalanceModel.fromJson(e)).toList();
  }

  // Future<Iterable<DealersBalanceModel>> getDealersBalanceByDealerCode(
  //     int dealerCode) async {
  //   final db = await database;
  //   List<Map<String, dynamic>> results = await db!
  //       .rawQuery("select * from DealersBalance where dealerCode ='';");
  //   return results.map((e) => DealersBalanceModel.fromJson(e));
  // }

  Future<List<PosTblDealersModel>> getDealerById(String dealer) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!
        .rawQuery("select * from Pos_TblDealers where Dealerid = '$dealer';");
    return results.map((e) => PosTblDealersModel.fromJson(e)).toList();
  }

  Future<List<PosTblDealersModel>> getDealerByIDSqlite(String dealer) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from Pos_TblDealers where DealerIDSqlite = '$dealer';");
    return results.map((e) => PosTblDealersModel.fromJson(e)).toList();
  }

  Future<List<SCTblItemPricesModel>> getItemPriceByPriceId(
      int priceid, int itemId) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery('''
    select ItemPrice1 
    from SC_TblItemPrices 
    where SC_TblItemPrices.ItemId = '$itemId' AND SC_TblItemPrices.PriceId = '$priceid' ; ''');
    // print(results.toList());
    return results.map((e) => SCTblItemPricesModel.fromJson(e)).toList();
  }


  Future<List<SCTblItemPricesModel>> getItemPriceByUnitId(
      int priceid, int itemId, int recid) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery('''
    select ItemPrice$recid 
    from SC_TblItemPrices 
    where SC_TblItemPrices.ItemId = '$itemId' AND SC_TblItemPrices.PriceId = '$priceid' ; ''');
    // print(results.toList());
    return results.map((e) => SCTblItemPricesModel.fromJson(e)).toList();
  }

  // Future<List<PosTblDealersModel>> getDealerSqliteDealerid(String dealer) async {
  //   final db = await database;
  //   List<Map<String,dynamic>> results = await db!.rawQuery("select * from Pos_TblDealers where DealerIDSqlite = '$dealer';");
  //   return results.map((e) => PosTblDealersModel.fromJson(e)).toList();
  // }
  Future<int> getDealerSqlId() async {
    final db = await database;
    List<Map<String, dynamic>> result = await db!.rawQuery(
        "select * from Pos_TblDealers order by dealerIDSqlite  desc;");
    if (result.isEmpty) {
      return 1;
    } else {
      List<PosTblDealersModel> x =
          result.map((e) => PosTblDealersModel.fromJson(e)).toList();
      return x[0].dealerIDSqlite + 1;
    }
  }

  Future<List<PosTblBarcodeDtl>> getItemByBarcode(String barcode) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery(
        "select * from Pos_TblBarcodeDtl where barcode = '$barcode';");
    return results.map((e) => PosTblBarcodeDtl.fromJson(e)).toList();
  }

  Future<List<SCTblItemsModel>> getItemByID(int itemID) async {
    final db = await database;
    List<Map<String, dynamic>> results = await db!
        .rawQuery("select * from SC_TblItems where itemID = '$itemID';");
    return results.map((e) => SCTblItemsModel.fromJson(e)).toList();
  }

  Future<List<FillSearchModel>> getAllItemDataByID(
      int itemID, int branchID, int dealerPriceListID,
      [int barcodeUnitID = 0, int lang = 0]) async {
    // var dealerPriceListID = 1003;
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery("""
        SELECT SC_TblItems.ItemID,case  when $lang = 1 then SC_TblUnits.UnitNameEn else SC_TblUnits.UnitNameAr end  as UnitName,
    SC_TblItem_Units.ConvParm,SC_TblItems.DevSalUnit AS UnitId,SC_TblItems.AvregCost AS ItemPrice
    , SC_TblItemPrices.ItemPrice1,
     SC_TblItems.AvregCost as ItemPrice1M,
     0 AS ItemPrice2,
     0 AS ItemPrice3,Avregcost,
    (CASE WHEN $dealerPriceListID <> 0 THEN $dealerPriceListID ELSE SC_TblItemPrices.PriceId END) AS PriceOrder
    ,CurrentStock, u2.ConvParm as ConvParm_Stock , 0 as DiscVal
    FROM SC_TblItems LEFT JOIN SC_TblItemPrices on SC_TblItems.ItemID = SC_TblItemPrices.ItemId and SC_TblItemPrices.PriceId =CASE WHEN $dealerPriceListID <> 0 THEN $dealerPriceListID ELSE SC_TblItemPrices.PriceId END
    inner JOIN SC_TblItem_Units on
    (case when $barcodeUnitID = 0 then SC_TblItems.DevSalUnit else $barcodeUnitID end) = SC_TblItem_Units.UnitId AND SC_TblItems.ItemID = SC_TblItem_Units.ItemId
    inner JOIN
    SC_TblUnits  on SC_TblUnits.UnitId = SC_TblItem_Units.UnitId  
    left join SC_TblItemStocks on SC_TblItemStocks.ItemId=SC_TblItems.ItemId and (SC_TblItemStocks.BranshId=$branchID or SC_TblItemStocks.BranshId is null)
   inner JOIN SC_TblItem_Units as u2 on SC_TblItems.ItemID = u2.ItemId AND SC_TblItems.DevStockUnit = u2.UnitId
    WHERE     (SC_TblItems.ItemID = $itemID) and SC_TblItemStocks.CurrentStock > 0
    Order by PriceOrder asc""");
    print('abc -> $results');
    return results.map((e) => FillSearchModel.fromJson(e)).toList();
  }

  Future<List<FillSearchModel>> getAllItemDataByIDOrder(
      int itemID, int branchID, int dealerPriceListID,
      [int barcodeUnitID = 0, int lang = 0]) async {
    // var dealerPriceListID = 1003;
    final db = await database;
    List<Map<String, dynamic>> results = await db!.rawQuery("""
        SELECT SC_TblItems.ItemID,case  when $lang = 1 then SC_TblUnits.UnitNameEn else SC_TblUnits.UnitNameAr end  as UnitName,
    SC_TblItem_Units.ConvParm,SC_TblItems.DevSalUnit AS UnitId,SC_TblItems.AvregCost AS ItemPrice
    , SC_TblItemPrices.ItemPrice1,
     SC_TblItems.AvregCost as ItemPrice1M,
     0 AS ItemPrice2,
     0 AS ItemPrice3,Avregcost,
    (CASE WHEN $dealerPriceListID <> 0 THEN $dealerPriceListID ELSE SC_TblItemPrices.PriceId END) AS PriceOrder
    ,0 AS CurrentStock, u2.ConvParm as ConvParm_Stock , 0 as DiscVal
    FROM SC_TblItems LEFT JOIN SC_TblItemPrices on SC_TblItems.ItemID = SC_TblItemPrices.ItemId and SC_TblItemPrices.PriceId =CASE WHEN $dealerPriceListID <> 0 THEN $dealerPriceListID ELSE SC_TblItemPrices.PriceId END
    inner JOIN SC_TblItem_Units on
    (case when $barcodeUnitID = 0 then SC_TblItems.DevSalUnit else $barcodeUnitID end) = SC_TblItem_Units.UnitId AND SC_TblItems.ItemID = SC_TblItem_Units.ItemId
    inner JOIN
    SC_TblUnits  on SC_TblUnits.UnitId = SC_TblItem_Units.UnitId  
   
   inner JOIN SC_TblItem_Units as u2 on SC_TblItems.ItemID = u2.ItemId AND SC_TblItems.DevStockUnit = u2.UnitId
    WHERE     (SC_TblItems.ItemID = $itemID) 
    Order by PriceOrder asc""");
    print('abc -> $results');
    return results.map((e) => FillSearchModel.fromJson(e)).toList();
  }

  Future<int> getMaxCode( int docType ) async {
    final db = await database;
    if (docType == 2 || docType ==18 || docType ==4) {
        List<Map<String, dynamic>> result = await db!
        .rawQuery("select * from Pos_TblSales where docType = $docType   order by serialIdSqlite desc;");
    if (result.isEmpty) {
      return 1;
    } else {
      List<PosTblSalesModel> x =
          result.map((e) => PosTblSalesModel.fromJson(e)).toList();
      return x[0].serialIdSqlite + 1;
    }
    }else if (docType == 11 || docType ==12){
              List<Map<String, dynamic>> result = await db!
        .rawQuery("select * from PR_TblTransMony where docType = $docType  order by serialIdSqlite desc;");
    if (result.isEmpty) {
      return 1;
    } else {
      List<PosTblSalesModel> x =
          result.map((e) => PosTblSalesModel.fromJson(e)).toList();
      return x[0].serialIdSqlite + 1;
    }

    }else{
      return 0;
    }
  
  }

  Future<int?> saveSalesInv(
      {required PosTblSalesModel hdr,
      required List<PosTblSalesDtlModel> dtl}) async {
    final db = await database;
    final id = await db?.insert('Pos_TblSales', hdr.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    for (var i = 0; i < dtl.length; i++) {
      await db?.insert('Pos_TblSalesDtl', dtl[i].toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    return id;
  }

  Future<bool> checkSerialIdExists(int serialIdSqlite) async {
    final db = await database;

    final result = await db?.rawQuery(
        'SELECT COUNT(*) as count FROM Pos_TblSales WHERE serialIdSqlite = ?',
        [serialIdSqlite]);

    int count = Sqflite.firstIntValue(result!) ?? 0;
    return count > 0;
  }


  Future<int?> updateSalesInv(
      {required PosTblSalesModel hdr,
        required List<PosTblSalesDtlModel> dtl}) async {
    final db = await database;
    final id = await db?.update('Pos_TblSales', hdr.toMap(),
        where: 'serialIdSqlite =${hdr.serialIdSqlite}',
        conflictAlgorithm: ConflictAlgorithm.replace);

    final List<PosTblSalesDtlModel> dtlData = await getDtlDataById(serialIdSqlite: id!);
    await SQLiteDbProvider.db
        .updateListProductsAdd(
        dtlData);
     db?.delete('Pos_TblSalesDtl',where: 'serialIdSqlite=${hdr.serialIdSqlite}');
    for (var i = 0; i < dtl.length; i++) {
      await db?.insert('Pos_TblSalesDtl', dtl[i].toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    return id;
  }
  Future<int?> saveCatchReceipt(
      {required PosTblTransMoneyModel hdr,
      required PosTblTransMoneyDtlModel dtl}) async {
    final db = await database;
    final id = await db?.insert('PR_TblTransMony', hdr.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
      await db?.insert('PR_TblTransMonyDtl', dtl.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    // for (var i = 0; i < dtl.length; i++) {
    //   await db?.insert('PR_TblTransMonyDtl', dtl[i].toMap(),
    //       conflictAlgorithm: ConflictAlgorithm.replace);
    // }
    return id;
  }

  readTableData(String sql) async {
    Database? mydb = await database;
    var response = mydb?.rawQuery(sql);
    return response;
  }

  insertDataInTabl(String sql) async {
    Database? mydb = await database;
    var response = mydb?.rawInsert(sql);
    return response;
  }

  Future<List<PosTblSalesModel>> getHdrData() async {
    final db = await database;
    List<Map<String, dynamic>> results =
        await db!.rawQuery('SELECT * FROM Pos_TblSales');
    return results.map((e) => PosTblSalesModel.fromJson(e)).toList();
  }
  Future<List<PosTblSalesModel>> getOfflineBills({
    int? dealerId,
    int? dealerIDSqlite,
    int? serialIdSqlite,
    String? docDate,
  }) async {
    final db = await database;

    // Base query
    String query = "SELECT * FROM Pos_TblSales";

    // List to store conditions
    List<String> conditions = [];

    // List to store query parameters
    List<dynamic> queryParams = [];

    if (dealerId != null) {
      conditions.add("dealerId =$dealerId");
     }
    if (dealerIDSqlite != null) {
      conditions.add("DealerIDSqlite =$dealerIDSqlite");
     }
    if (serialIdSqlite != null) {
      conditions.add("serialIdSqlite =$serialIdSqlite");
     }
    if (docDate != null) {
      conditions.add("DATE(docDate) = '$docDate'");

    }

    // Append conditions to query if there are any
    if (conditions.isNotEmpty) {
      query += " WHERE " + conditions.join(" AND ");
    }
print(query);
    // Execute the query
    List<Map<String, dynamic>> results = await db!.rawQuery(query, queryParams);
print(results);
    return results.map((e) => PosTblSalesModel.fromJson(e)).toList();
  }


  Future<List<PosPricesModel>> getPosPriceData() async {
    final db = await database;
    List<Map<String, dynamic>> results =
        await db!.rawQuery('SELECT * FROM Pos_Prices');
    return results.map((e) => PosPricesModel.fromJson(e)).toList();
  }

  Future<List<SCTblItemUnitsModel>> getItemUnitsData(int itemid) async {
    final db = await database;
    List<Map<String, dynamic>> results =
    await db!.rawQuery('SELECT * FROM SC_TblItem_Units WHERE ItemID = $itemid');
    return results.map((e) => SCTblItemUnitsModel.fromJson(e)).toList();
  }


  Future<List<PosTblSalesDtlModel>> getDtlData({required}) async {
    final db = await database;
    List<Map<String, dynamic>> results =
        await db!.rawQuery('SELECT * FROM Pos_TblSalesDtl');
    return results.map((e) => PosTblSalesDtlModel.fromJson(e)).toList();
  }
  Future<List<PosTblSalesDtlModel>> getDtlDataById({required int serialIdSqlite}) async {
    final db = await database;
    List<Map<String, dynamic>> results =
        await db!.rawQuery('SELECT * FROM Pos_TblSalesDtl where serialIdSqlite = $serialIdSqlite');
    return results.map((e) => PosTblSalesDtlModel.fromJson(e)).toList();
  }

Future<List<UnitModel>> getAllUnits() async {
final Database? db = await SQLiteDbProvider.db.database; // ✅ فتح قاعدة البيانات بشكل صحيح

final List<Map<String, dynamic>> result = await db!.query('SC_TblUnits'); // ✅ جلب البيانات

return result.map((unit) => UnitModel.fromMap(unit)).toList(); // ✅ تحويل البيانات لكائنات UnitModel
}


Future<List<SCTblUnitsModel>> getUnitsByItemId(int itemId) async {
final Database? db = await SQLiteDbProvider.db.database;

// استرجاع unitId من جدول SC_TblItem_Units بناءً على itemId
final List<Map<String, dynamic>> itemUnits = await db!.query(
'SC_TblItem_Units',
where: 'ItemID = ?',
whereArgs: [itemId],
);

// استخراج قائمة unitIds من النتيجة
final List<int> unitIds = itemUnits.map((unit) => unit['UnitId'] as int).toList();

// استرجاع تفاصيل الوحدات من جدول SC_TblUnits بناءً على unitIds
final List<Map<String, dynamic>> units = await db.query(
'SC_TblUnits',
where: 'UnitId IN (${unitIds.map((_) => '?').join(',')})',
whereArgs: unitIds,
);

// تحويل النتيجة إلى List<SCTblUnitsModel>
return units.map((unit) => SCTblUnitsModel.fromJson(unit)).toList();
}

Future<List<UnitModel>> getUnitPriceByUnitId(int unitId, int itemId, int priceId) async {
final db = await database;
final List<Map<String, dynamic>> maps = await db!.rawQuery('''
    SELECT
      u.UnitId,
      u.UnitNameAr,
      iu.ConvParm, -- قد يكون هذا السعر أو نسبة التحويل
      p.PriceId,
      p.PriceDisc
    FROM SC_TblItem_Units iu
    JOIN SC_TblUnits u ON iu.UnitId = u.UnitId
    JOIN Pos_Prices p ON p.PriceId = ?
    WHERE iu.ItemID = ? AND iu.UnitId = ?;
  ''', [priceId, itemId, unitId]);

return List.generate(maps.length, (i) {
return UnitModel(
unitId: maps[i]['UnitId'],
unitNameAr: maps[i]['UnitNameAr'],
unitPrice: maps[i]['ConvParm'], unitNameEn: '', // إذا كان السعر الحقيقي هنا
);
});
}



  Future<int> updateSaleDetail(Database db, PosTblSalesDtlModel model) async {
    // تحديد الأعمدة التي سيتم تعديلها
    Map<String, dynamic> updatedData = {
      'itemName': model.itemName,   // تعديل اسم الصنف
      'quantity': model.quantity,   // تعديل الكمية
      'itemPrice': model.itemPrice, // تعديل السعر
    };

    // تحديد العمود الذي سيستخدم في شرط التعديل (هنا نستخدم itemId)
    return await db.update(
      'Pos_TblSales', // اسم الجدول
      updatedData,    // البيانات الجديدة للتعديل
      where: 'itemId = ?', // شرط التعديل باستخدام itemId
      whereArgs: [model.itemId], // القيمة التي سيتم التعديل عليها (itemId)
    );
  }

  Future<List<PosTblTransMoneyModel>> getHdrReceiptData() async {
    final db = await database;
    List<Map<String, dynamic>> results =
        await db!.rawQuery('SELECT * FROM PR_TblTransMony');
    return results.map((e) => PosTblTransMoneyModel.fromJson(e)).toList();
  }
    Future<List<PosTblTransMoneyDtlModel>> getDtlRecieptData() async {
    final db = await database;
    List<Map<String, dynamic>> results =
        await db!.rawQuery('SELECT * FROM PR_TblTransMonyDtl');
    return results.map((e) => PosTblTransMoneyDtlModel.fromJson(e)).toList();
  }

  Future<void> deleteTableData(String tableName) async {
    final db = await database;
    await db?.delete(tableName);
  }

  Future<void> deleteAllDataInApp() async {
    final db = await database;

    List<String> tableNames = [
      'SC_TblItems',
      'SC_TblItem_Units',
      'SC_TblItemStocks',
      'Pos_Prices',
      'SC_TblUnits',
      'Pos_TblBarcodeDtl',
      'Pos_TblAgent',
      'SC_TblItemPrices',
      'Pos_TblDealers',
      'MG_TblDocs',
      'Pos_TblSales',
      'Pos_TblSalesDtl',
      'AgentBox',
      'UserPerm',
      'DealersBalance'
    ];

    Batch batch = db!.batch();

    for (String table in tableNames) {
      batch.delete(table);
    }

    await batch.commit(noResult: true);
  }

  Future<void> updateItemStock(int itemId, int branchId, num newValue) async {
    final db = await database;
    await db?.update(
      'SC_TblItemStocks',
      {'CurrentStock': newValue},
      where: 'itemId = ? AND BranshId = ?',
      whereArgs: [itemId, branchId],
    );
  }

  Future<void> _updateProductQuantity(
      int itemId, int branchId, num quantitySold) async {
    final db = await database;

    // Get the current quantity
    List<Map<String, dynamic>> result = await db!.query(
      'SC_TblItemStocks',
      columns: ['CurrentStock'],
      where: 'ItemID = ? AND BranshId = ?',
      whereArgs: [itemId, branchId],
    );

    if (result.isNotEmpty) {
      num currentQuantity = result.first['CurrentStock'];
      num newQuantity = currentQuantity - quantitySold;

      // Update the quantity in the database
      await db.update(
        'SC_TblItemStocks',
        {'CurrentStock': newQuantity},
        where: 'ItemID = ? AND BranshId = ?',
        whereArgs: [itemId, branchId],
      );
    }
  }

Future<void> _returnupdateProductQuantity(
int itemId, int branchId, num quantitySold) async {
final db = await database;

// Get the current quantity
List<Map<String, dynamic>> result = await db!.query(
'SC_TblItemStocks',
columns: ['CurrentStock'],
where: 'ItemID = ? AND BranshId = ?',
whereArgs: [itemId, branchId],
);

if (result.isNotEmpty) {
num currentQuantity = result.first['CurrentStock'];
num newQuantity = currentQuantity + quantitySold;

// Update the quantity in the database
await db.update(
'SC_TblItemStocks',
{'CurrentStock': newQuantity},
where: 'ItemID = ? AND BranshId = ?',
whereArgs: [itemId, branchId],
);
}
}

Future<void> _updateProductAddQuantity(
int itemId, int branchId, num quantitySold) async {
final db = await database;

// Get the current quantity
List<Map<String, dynamic>> result = await db!.query(
'SC_TblItemStocks',
columns: ['CurrentStock'],
where: 'ItemID = ? AND BranshId = ?',
whereArgs: [itemId, branchId],
);

if (result.isNotEmpty) {
num currentQuantity = result.first['CurrentStock'];
num newQuantity = currentQuantity + quantitySold;

// Update the quantity in the database
await db.update(
'SC_TblItemStocks',
{'CurrentStock': newQuantity},
where: 'ItemID = ? AND BranshId = ?',
whereArgs: [itemId, branchId],
);
}
}

  Future<void> updateListProducts(
      List<PosTblSalesDtlModel> soldProducts) async {
    for (PosTblSalesDtlModel product in soldProducts) {
      await _updateProductQuantity(product.itemId, product.branchIdDtl,
          (product.quantity * product.convParm));
    }
  }

Future<void> returnupdateListProducts(
List<PosTblSalesDtlModel> soldProducts) async {
for (PosTblSalesDtlModel product in soldProducts) {
await _returnupdateProductQuantity(product.itemId, product.branchIdDtl,
(product.quantity * product.convParm));
}
}

  Future<void> updateListProductsAdd(
      List<PosTblSalesDtlModel> soldProducts) async {
    for (PosTblSalesDtlModel product in soldProducts) {
      await _updateProductAddQuantity(product.itemId, product.branchIdDtl,
          (product.quantity * product.convParm));
    }
  }

  Future<void> initializeBoxCash() async {
    final db = await database;
    var result = await db!.query('BoxCash');
    if (result.isEmpty) {
      // Insert initial boxCashValue of 0
      await db.insert('BoxCash', {'boxCashValue': 0.0});
    }
  }

  //2103064.5
//2128064.5
  Future<void> addCashInvoice(double invoiceTotal) async {
    final db = await database;

    var result = await db!.query('Pos_TblAgent');
    if (result.isEmpty) {
      await db.insert('Pos_TblAgent', {'stock_balance': 0.0});
    } else {
      // double currentBoxCashValue = (result[0]['stock_balance']).toDouble() ;
      double currentBoxCashValue =
          double.parse(result[0]['stock_balance'].toString());
      // Calculate the new boxCashValue
      double newBoxCashValue = currentBoxCashValue + invoiceTotal;

      // Update the boxCashValue in the BoxCash table
      await db.update(
        'Pos_TblAgent',
        {'stock_balance': newBoxCashValue},
      );
      print("Done add the total to cash");
    }
  }

Future<void> returnCashInvoice(double invoiceTotal) async {
final db = await database;

var result = await db!.query('Pos_TblAgent');
if (result.isEmpty) {
await db.insert('Pos_TblAgent', {'stock_balance': 0.0});
} else {
// double currentBoxCashValue = (result[0]['stock_balance']).toDouble() ;
double currentBoxCashValue =
double.parse(result[0]['stock_balance'].toString());
// Calculate the new boxCashValue
double newBoxCashValue = currentBoxCashValue - invoiceTotal;

// Update the boxCashValue in the BoxCash table
await db.update(
'Pos_TblAgent',
{'stock_balance': newBoxCashValue},
);
print("Done add the total to cash");
}
}

  Future<List<Map<String, Object?>>> getBoxCashValue() async {
    final db = await database;

    var result = await db!.query('BoxCash');
    // print(result);

    return result;
  }

  Future<void> updateAgentBoxMoney(num newBoxMoney) async {
    final db = await database;

    await db!.update(
      'Pos_TblAgent',
      {'stock_balance': newBoxMoney},
    );
  }

  // Future<void> addDealerAgelMoneytoBalance(double invoiceTotal,int idUser) async {
  //   final db = await database;

  //   var result = await db!.query('DealersBalance');
  //   if (result.isEmpty) {
  //     await db.insert('DealersBalance', {'balance': 0.0});
  //   } else {
  //     double currentBoxCashValue =   (result[0]['stock_balance'] as int).toDouble();

  //     // Calculate the new boxCashValue
  //     double newBoxCashValue = currentBoxCashValue + invoiceTotal;

  //     // Update the boxCashValue in the BoxCash table
  //     await db.update(
  //       'Pos_TblAgent',
  //       {'stock_balance': newBoxCashValue},
  //     );
  //     print("Done add the total to cash");
  //   }
  // }
  Future<void> updateFieldById(int userId, num newValue) async {
    final db = await database;

    await db!.update(
      'DealersBalance',
      {'balance': newValue},
      where: 'dealerID_ = ?',
      whereArgs: [userId],
    );
  }
    Future<void> updateDealerBalanceById(int userId, num newValue) async {
    final db = await database;

    await db!.update(
      'DealersBalance',
      {'balance': newValue},
      where: 'dealerID_ = ?',
      whereArgs: [userId],
    );
  }

  Future<void> addBalanceToDealerBalanceById(int userId, num newValue) async {
    final db = await database;

    // Get the current value
    final List<Map<String, dynamic>> result = await db!.query(
      'DealersBalance',
      columns: ['balance'],
      where: 'dealerID_ = ?',
      whereArgs: [userId],
    );

    if (result.isNotEmpty) {
      final currentValue = result.first['balance'] as num;

      // Add the new value to the current value
      final updatedValue = currentValue + newValue;

      // Update the field with the new value
      await db.update(
        'DealersBalance',
        {'balance': updatedValue},
        where: 'dealerID_ = ?',
        whereArgs: [userId],
      );
    }
  }

Future<void> returnBalanceToDealerBalanceById(int userId, num newValue) async {
final db = await database;

// Get the current value
final List<Map<String, dynamic>> result = await db!.query(
'DealersBalance',
columns: ['balance'],
where: 'dealerID_ = ?',
whereArgs: [userId],
);

if (result.isNotEmpty) {
final currentValue = result.first['balance'] as num;

// Add the new value to the current value
final updatedValue = currentValue - newValue;

// Update the field with the new value
await db.update(
'DealersBalance',
{'balance': updatedValue},
where: 'dealerID_ = ?',
whereArgs: [userId],
);
}
}
    Future<void> reduceBalanceToDealerBalanceById(int? userId, num newValue) async {
    final db = await database;

    // Get the current value
    final List<Map<String, dynamic>> result = await db!.query(
      'DealersBalance',
      columns: ['balance'],
      where: 'dealerID_ = ?',
      whereArgs: [userId],
    );

    if (result.isNotEmpty) {
      final currentValue = result.first['balance'] as num;

      // Add the new value to the current value
      final updatedValue = currentValue - newValue;

      // Update the field with the new value
      await db.update(
        'DealersBalance',
        {'balance': updatedValue},
        where: 'dealerID_ = ?',
        whereArgs: [userId],
      );
    }
  }
  Future<void> deleteSalesBySerialId(int serialIdSqlite) async {
    final db = await database;

    if (db != null) {
      await db.transaction((txn) async {
        // Delete from Pos_TblSalesDtl first (to maintain foreign key constraints, if any)
        await txn.delete(
          'Pos_TblSalesDtl',
          where: 'serialIdSqlite = $serialIdSqlite',
         );

        // Delete from Pos_TblSales
        await txn.delete(
          'Pos_TblSales',
          where: 'serialIdSqlite = $serialIdSqlite',
         );
      });

      print("Deleted records with serialIdSqlite = $serialIdSqlite");
      notifyListeners(); // Notify UI about changes if using Provider
    } else {
      print("Database not initialized");
    }
  }

}
