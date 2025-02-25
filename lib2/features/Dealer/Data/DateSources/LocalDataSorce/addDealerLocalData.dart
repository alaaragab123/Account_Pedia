// ignore_for_file: camel_case_types, file_names, non_constant_identifier_names, use_build_context_synchronously, avoid_print

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:rflutter_alert/rflutter_alert.dart';

abstract class addDealerLocalDaraSource {
  AddDealerExecute(String username, String phone, String TaxNumber,
      String commercialNumber, String Address, BuildContext context);
}

class addDealerLocalDaraSourceImpl extends addDealerLocalDaraSource {
  @override
  AddDealerExecute(String username, String phone, String TaxNumber,
      String commercialNumber, String Address, context) async {
    var agents = await SQLiteDbProvider.db.getAgent();
    var x = await SQLiteDbProvider.db.getDealerSqlId();
    SQLiteDbProvider db = SQLiteDbProvider();

    if (agents.isNotEmpty) {
      AgentModel agent = agents[0];
      print("Value_OF_agent_Data=======$agent");
      int res = await db.insertDataInTabl('''
                       INSERT INTO Pos_TblDealers 
                       (StoreId,AgentID,RegionID,DealerIDSqlite,DealerName,Mobile,Address,Segel,TaxCard)
                       VALUES("${agents[0].branchID}","${agents[0].agentlID}","${agents[0].regionID}",$x,
                       "$username","$phone","$Address",
                       "$commercialNumber","$TaxNumber") ''');
      print("ValueOfres =========$res");
      print("/////////////////Dealer-Added//////////////");
      Alert(
        context: context,
        title: "تم الاضافة",
        desc: "تم إضافة بيانات العميل بنجاح",
        image: Image.asset("assets/images/success.png"),
        buttons: [
          DialogButton(
            child: const Text(
              "OK",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ).show();
      print("/////////////////Data-Cleared//////////////");
    }
  }
}
