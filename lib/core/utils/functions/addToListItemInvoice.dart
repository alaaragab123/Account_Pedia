// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/fill_search_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitems_model.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/Globals/GlobalVariables.dart';
import 'package:pediaPOS/core/utils/functions/calcFunction.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
  var controlerItemName = TextEditingController();
  late AgentModel agent;
  BuildContext? context;

Future<void> addItemToGrid(SCTblItemsModel item,[int barcodeUnitID = 0, String codeDtl = '', String barcode = '']) async {
    List<FillSearchModel> fillSearch = await SQLiteDbProvider.db
        .getAllItemDataByID(item.itemID, agent.branchID, barcodeUnitID);
    // var x=GlobalVariables.dtl.firstWhere((element) => element.itemId==item.itemID);
    PosTblSalesDtlModel dtl1 = PosTblSalesDtlModel(
        recId: GlobalVariables.dtl.length + 1,
        serialId: 0,
        serialIdSqlite: GlobalVariables.hdr[0].serialIdSqlite,
        codeDtl: codeDtl == "" ? getCodeDtl(item.itemID.toString()) : codeDtl,
        branchIdDtl: agent.branchID,
        barCode: barcode,
        itemId: item.itemID,
        quantity: 1,
        stockQuantity: fillSearch[0].currentStock,
        unitId: item.devSalUnit,
        convParm: fillSearch[0].convParm,
        itemCost: item.lastCost,
        itemPrice: fillSearch[0].itemPrice1,
        itemCprice: fillSearch[0].itemPrice,
        totalCost: fillSearch[0].itemPrice,
        discPDtl: 0,
        discvDtl: 0,
        totDiscDtl: 0,
        totAddDtl: 0,
        netPrice: fillSearch[0].itemPrice1,
        invDistDisc: 0,
        invDistTotDisc: 0,
        invDistTotAdd: 0,
        priceID: fillSearch[0].priceOrder,
        salesDtlNote: "",
        discPDtl2: 0,
        discPDtl3: 0,
        totAddDtl2: 0,
        totAddDtl3: 0,
        totalPrice: fillSearch[0].itemPrice1,
        taxDtl1: item.tax1,
        taxDtl2: item.tax2,
        taxDtl3: item.tax3,
        taxDtlval1: fillSearch[0].itemPrice1 * item.tax1 / 100,
        taxDtlval2: fillSearch[0].itemPrice1 * item.tax2 / 100,
        taxDtlval3: fillSearch[0].itemPrice1 * item.tax3 / 100,
        itemName: item.itemName,
        unitName: item.unitName);
    FocusScope.of(context!).unfocus();
      controlerItemName.text = "";
      GlobalVariables.dtl.add(dtl1);
      //calc();
       
  }
 
 
 
 
   String getCodeDtl(String itemCode) {
    return "${itemCode}000000";
  }