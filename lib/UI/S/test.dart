// // ignore_for_file: body_might_complete_normally_catch_error

// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:internet_connection_checker/internet_connection_checker.dart';
// import 'package:pediaPOS/Data/API_Methods/sales_data.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
// import 'package:pediaPOS/Globals/globalVariables.dart';
// import 'package:pediaPOS/UI/Pdf/New_GeneratePdf.dart';
// import 'package:pediaPOS/core/utils/functions/calcFunction.dart';
// import 'package:pediaPOS/core/utils/network/sqlite.dart';
// import 'package:pediaPOS/helpers/AlertDialog.dart';
// import 'package:whatsapp_share/whatsapp_share.dart';

// class test extends StatefulWidget {
//   const test({super.key});

//   @override
//   State<test> createState() => _testState();
// }

// class _testState extends State<test> {
//   @override
//   Widget build(BuildContext context) {
//       var Api = SalesData();

//     return Scaffold(
//       body: ElevatedButton(
//         child: const Text("حفظ"),
//           onPressed: () async {
//             bool result = await InternetConnectionChecker().hasConnection;
//              if (result == true)  {
//               print("Value Of Result = $result");
//             print("========DeforeDone-====");

                
//                     try{
//                     final response = await Api.salesInsert(GlobalVariables.hdr, GlobalVariables.dtl);
//                     if (response[0]["Result"] == "O.K") {
//                       List < PosTblDealersModel> dealerNum;
//                       if(GlobalVariables.hdr[0].dealerId==0){
//                         dealerNum= await SQLiteDbProvider.db.getDealerByIDSqlite (GlobalVariables.hdr[0].dealerIDSqlite.toString());

//                       }else {
//                         dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdr[0].dealerId.toString());
//                       }
//                       setState(()  {
//                       Navigator.pop(context);
//                       showDialog(
//                         context: context,
//                         builder: (BuildContext context) => saveInvoiceDialog(
//                             context: context,
//                             printEvent: () async {
//                               var userID = GlobalVariables.hdr[0].userCreate;
//                               var agent = GlobalVariables.hdr[0].agentId;
//                               var x = await SQLiteDbProvider.db.getMaxCode();
//                               GlobalVariables.hdr.clear();
//                               GlobalVariables.dtl.clear();
//                               PosTblSalesModel hdr1 = PosTblSalesModel(
//                                   serialIdSqlite: x,
//                                   agentId: agent,
//                                   payKind: 1,
//                                   userCreate: userID,
//                                   createDate: DateTime.now().toString(),
//                                   printCount: 0,
//                                   serialID: 0,
//                                   docDate: DateTime.now().toString(),
//                                   docCase: 0,
//                                   docOn: 0,
//                                   docOnID: 0,
//                                   refNo: x.toString());
//                               GlobalVariables.hdr.add(hdr1);
//                               Navigator.pop(context);
//                             },
//                             whatsEvent: () async {

//                                     File file = await generatePdfAndsendtowhatsapp(
//                                       DataOfDtl: GlobalVariables.dtl,
//                                       DataOfHdr: GlobalVariables.hdr,
//                                     );
//                                     await WhatsappShare.isInstalled(
//                                         package: Package.whatsapp)
//                                         .then((val) async {
//                                       await WhatsappShare.shareFile(

//                                         phone: '2${dealerNum[0].mobile}',
                                      
//                                         filePath: [(file.path)],
//                                       ).catchError((error) {
//                                       });
//                                     });
//                                     var userID = GlobalVariables.hdr[0].userCreate;
//                                     var agent = GlobalVariables.hdr[0].agentId;
//                                     var x = await SQLiteDbProvider.db.getMaxCode();
//                                     GlobalVariables.hdr.clear();
//                                     GlobalVariables.dtl.clear();
//                                     PosTblSalesModel hdr1 = PosTblSalesModel(
//                                         serialIdSqlite: x,
//                                         agentId: agent,
//                                         payKind: 1,
//                                         userCreate: userID,
//                                         createDate: DateTime.now().toString(),
//                                         printCount: 0,
//                                         serialID: 0,
//                                         docDate: DateTime.now().toString(),
//                                         docCase: 0,
//                                         docOn: 0,
//                                         docOnID: 0,
//                                         refNo: x.toString());
//                                     GlobalVariables.hdr.add(hdr1);
//                                     Navigator.pop(context);
//                                   },
//                                   finishEvent: () async {
//                                     var userID = GlobalVariables.hdr[0].userCreate;
//                                     var agent = GlobalVariables.hdr[0].agentId;
//                                     var x = await SQLiteDbProvider.db.getMaxCode();
//                                     GlobalVariables.hdr.clear();
//                                     GlobalVariables.dtl.clear();
//                                     PosTblSalesModel hdr1 = PosTblSalesModel(
//                                         serialIdSqlite: x,
//                                         agentId: agent,
//                                         payKind: 1,
//                                         userCreate: userID,
//                                         createDate: DateTime.now().toString(),
//                                         printCount: 0,
//                                         serialID: 0,
//                                         docDate: DateTime.now().toString(),
//                                         docCase: 0,
//                                         docOn: 0,
//                                         docOnID: 0,
//                                         refNo: x.toString());
//                                     GlobalVariables.hdr.add(hdr1);
//                                     Navigator.pop(context);
//                                   },
//                                   invoiceNum:
//                                   GlobalVariables.hdr[0].serialIdSqlite.toString()),
//                             );

//                               calc();
//                             });

//                       }

//            } catch(e){
//             print(e);
//            } 
//           }
         
//   })
//     );
//   }
// }
