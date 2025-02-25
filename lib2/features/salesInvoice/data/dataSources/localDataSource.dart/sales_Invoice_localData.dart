// ignore_for_file: file_names
// // ignore_for_file: camel_case_types, file_names, non_constant_identifier_names, use_build_context_synchronously

// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter_typeahead/flutter_typeahead.dart';
// import 'package:internet_connection_checker/internet_connection_checker.dart';
// import 'package:pediaPOS/Data/API_Methods/Sales_data.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblbarcodedtl.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitems_model.dart';
// import 'package:pediaPOS/Globals/GlobalVariables.dart';
// import 'package:pediaPOS/UI/Pdf/New_GeneratePdf.dart';
// import 'package:pediaPOS/UI/Sales/addInvoice.dart';
// import 'package:pediaPOS/core/utils/functions/addToListItemInvoice.dart';
// import 'package:pediaPOS/core/utils/functions/calcFunction.dart';
// import 'package:pediaPOS/core/utils/network/sqlite.dart';
// import 'package:pediaPOS/myjob/item_design_begin.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:whatsapp_share/whatsapp_share.dart';
// import 'package:qrscan/qrscan.dart' as scanner;

// abstract class salesInvoiceLocalDataSource {
//   Future<List<SCTblItemsModel>> ExecuteGetItemByName(String itemname);
//   Future<List<PosTblDealersModel>> executeGetDealerByName(String dealername);
//   ExecuteBuildDtlinvoice(BuildContext context, int index);
//   ExecuteBuildHdrinvoice(BuildContext context, String name, String total,
//       String Disc, String paid, String Rest, String HdrNote);
//   ExecuteGetItemByBarCode();
// }

// class salesInvoiceLocalDataSourceImpl extends salesInvoiceLocalDataSource {
//   @override
//   ExecuteBuildDtlinvoice(BuildContext context, int index) {
//     // TODO: implement ExecuteBuildDtlinvoice
//     throw UnimplementedError();
//   }

//   @override
//   ExecuteBuildHdrinvoice(BuildContext context, String name, String total,
//       String Disc, String paid, String Rest, String HdrNote) async {
//     PayKind? _payKind;
//     late int selectedPayKind;
//     var Api = SalesData();
//     var name = TextEditingController();
//     var total = TextEditingController();
//     var Disc = TextEditingController();
//     var paid = TextEditingController();
//     var Rest = TextEditingController();
//     var HdrNote = TextEditingController();

//     if (GlobalVariables.hdr.isEmpty) {
//       PosTblSalesModel hdr1 = PosTblSalesModel(
//           serialIdSqlite: await SQLiteDbProvider.db.getMaxCode());
//       GlobalVariables.hdr.add(hdr1);
//     }
//     PosTblSalesModel hdr = GlobalVariables.hdr[0];
//     total.text = hdr.docTotal.toString();
//     Disc.text = hdr.discP.toString();
//     paid.text = hdr.monyCash.toString();
//     Rest.text = (hdr.docNetPrice - hdr.monyCash).toString();
//     name.text = hdr.dealerName;
//     selectedPayKind = hdr.payKind;
//     showDialog(
//       context: context,
//       builder: (BuildContext context) => StatefulBuilder(
//         builder: (context, StateSetter setState) => AlertDialog(
//           content: SingleChildScrollView(
//             child: Column(
//                 textDirection: TextDirection.rtl,
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: <Widget>[
//                   Row(
//                     children: <Widget>[
//                       Expanded(
//                         flex: 1,
//                         child: Radio(
//                           activeColor: Colors.blue,
//                           value: PayKind.visa,
//                           groupValue: _payKind,
//                           onChanged: (PayKind? value) {
//                             setState(
//                               () {
//                                 _payKind = value;
//                                 GlobalVariables.hdr[0].payKind = 5;
//                                 selectedPayKind = 5;
//                                 print(
//                                     "PayKind Value :  ${GlobalVariables.hdr[0].payKind}");
//                               },
//                             );
//                           },
//                         ),
//                       ),
//                       const Text(
//                         ' بطاقة',
//                         style: TextStyle(
//                             fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                       Expanded(
//                         flex: 1,
//                         child: Radio(
//                           activeColor: Colors.blue,
//                           value: PayKind.agel,
//                           groupValue: _payKind,
//                           onChanged: (PayKind? value) {
//                             setState(
//                               () {
//                                 _payKind = value;
//                                 GlobalVariables.hdr[0].payKind = 2;
//                                 selectedPayKind = 2;
//                               },
//                             );
//                           },
//                         ),
//                       ),
//                       const Text(
//                         'أجل',
//                         style: TextStyle(
//                             fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                       Expanded(
//                         flex: 1,
//                         child: Radio(
//                           activeColor: Colors.blue,
//                           value: PayKind.cash,
//                           groupValue: _payKind,
//                           onChanged: (PayKind? value) {
//                             setState(() {
//                               _payKind = value;
//                               GlobalVariables.hdr[0].payKind = 1;
//                               selectedPayKind = 1;
//                             });
//                           },
//                         ),
//                       ),
//                       const Text(
//                         'نقدي',
//                         style: TextStyle(
//                             fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(
//                     height: 10.0,
//                   ),
//                   SizedBox(
//                     height: 35,
//                     child: Row(
//                       textDirection: TextDirection.rtl,
//                       children: [
//                         const Text(
//                             textDirection: TextDirection.rtl, "الإجمالي"),
//                         const SizedBox(
//                           width: 10.0,
//                         ),
//                         Expanded(
//                           child: Container(
//                               height: 35,
//                               padding: const EdgeInsets.all(6.0),
//                               decoration: BoxDecoration(
//                                 border: Border.all(color: Colors.black54),
//                                 borderRadius: const BorderRadius.all(
//                                     Radius.circular(
//                                         5.0) //                 <--- border radius here
//                                     ),
//                               ),
//                               child: Text(
//                                   textDirection: TextDirection.rtl,
//                                   GlobalVariables.hdr[0].docTotal.toString())),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(
//                     height: 10.0,
//                   ),
//                   SizedBox(
//                     height: 35,
//                     child: Row(
//                       textDirection: TextDirection.rtl,
//                       children: [
//                         const Text(textDirection: TextDirection.rtl, "الخصم"),
//                         const SizedBox(
//                           width: 10.0,
//                         ),
//                         Expanded(
//                           child: Focus(
//                             child: TextField(
//                               controller: Disc,
//                               textDirection: TextDirection.rtl,
//                               showCursor: false,
//                               keyboardType: TextInputType.number,
//                               onTap: () => Disc.selection = TextSelection(
//                                   baseOffset: 0,
//                                   extentOffset: Disc.value.text.length),
//                               onChanged: (text) {
//                                 setState(() {
//                                   GlobalVariables.hdr[0].discP =
//                                       double.parse(text);
//                                 });
//                               },
//                               decoration: const InputDecoration(
//                                   prefixIcon: Icon(Icons.percent),
//                                   border: OutlineInputBorder()),
//                             ),
//                             onFocusChange: (hasFocus) {
//                               if (hasFocus == false) {
//                                 FocusScope.of(context).unfocus();
//                                 calc();
//                               }
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(
//                     height: 10.0,
//                   ),
//                   SizedBox(
//                     height: 35,
//                     child: Row(
//                       textDirection: TextDirection.rtl,
//                       children: [
//                         const Text(textDirection: TextDirection.rtl, "المدفوع"),
//                         const SizedBox(
//                           width: 10.0,
//                         ),
//                         Expanded(
//                           child: Focus(
//                             child: TextField(
//                               controller: paid,
//                               textDirection: TextDirection.rtl,
//                               showCursor: false,
//                               keyboardType: TextInputType.number,
//                               onTap: () => paid.selection = TextSelection(
//                                   baseOffset: 0,
//                                   extentOffset: paid.value.text.length),
//                               onChanged: (text) {
//                                 setState(() {
//                                   GlobalVariables.hdr[0].monyCash =
//                                       double.parse(text);
//                                 });
//                               },
//                               decoration: const InputDecoration(
//                                   border: OutlineInputBorder()),
//                             ),
//                             onFocusChange: (hasFocus) {
//                               if (hasFocus == false) {
//                                 FocusScope.of(context).unfocus();
//                               }
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(
//                     height: 10.0,
//                   ),
//                   SizedBox(
//                     height: 35,
//                     child: Row(
//                       textDirection: TextDirection.rtl,
//                       children: [
//                         const Text(textDirection: TextDirection.rtl, "الباقي"),
//                         const SizedBox(
//                           width: 10.0,
//                         ),
//                         Expanded(
//                           child: Container(
//                               height: 35,
//                               padding: const EdgeInsets.all(6.0),
//                               decoration: BoxDecoration(
//                                 border: Border.all(color: Colors.black54),
//                                 borderRadius: const BorderRadius.all(
//                                     Radius.circular(
//                                         5.0) //                 <--- border radius here
//                                     ),
//                               ),
//                               child: Text(
//                                   textDirection: TextDirection.rtl,
//                                   (GlobalVariables.hdr[0].docNetPrice -
//                                           GlobalVariables.hdr[0].monyCash)
//                                       .toStringAsFixed(2))),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(
//                     height: 10.0,
//                   ),
//                   Row(children: [
//                     Expanded(
//                       child: TypeAheadField<PosTblDealersModel>(
//                         hideOnEmpty: true,
//                         hideOnSelect: true,
//                         hideWithKeyboard: true,
//                         hideOnUnfocus: true,
//                         controller: name,
//                         suggestionsCallback: (pattern) async {
//                           if (pattern.length > 1) {
//                             return await SQLiteDbProvider.db
//                                 .getDealerByName(pattern);
//                           } else {
//                             return [];
//                           }
//                         },
//                         builder: (context, controller, focusNode) {
//                           return Padding(
//                             padding: const EdgeInsets.all(16.0),
//                             child: TextField(
//                                 textDirection: TextDirection.rtl,
//                                 controller: controller,
//                                 focusNode: focusNode,
//                                 autofocus: false,
//                                 decoration: const InputDecoration(
//                                     border: OutlineInputBorder(),
//                                     labelText: 'اسم العميل')),
//                           );
//                         },
//                         itemBuilder: (context, dealer) {
//                           final x = dealer;
//                           return ListTile(
//                             title: Text(x.dealerName),
//                           );
//                         },
//                         onSelected: (dealer) async {
//                           setState(() {
//                             name.text = dealer.dealerName;
//                             FocusScope.of(context).unfocus();
//                             GlobalVariables.hdr[0].dealerId = dealer.dealerID;
//                             GlobalVariables.hdr[0].dealerIDSqlite =
//                                 dealer.dealerIDSqlite;
//                             GlobalVariables.hdr[0].dealerName =
//                                 dealer.dealerName;
//                           });
//                         },
//                       ),
//                     ),
//                   ]),
//                   const SizedBox(
//                     height: 10.0,
//                   ),
//                   SizedBox(
//                     height: 35,
//                     child: Row(
//                       textDirection: TextDirection.rtl,
//                       children: [
//                         const Text(textDirection: TextDirection.rtl, "ملاحظات"),
//                         const SizedBox(
//                           width: 10.0,
//                         ),
//                         Expanded(
//                           child: TextField(
//                             controller: HdrNote,
//                             textDirection: TextDirection.rtl,
//                             decoration: const InputDecoration(
//                                 border: OutlineInputBorder()),
//                           ),
//                         )
//                       ],
//                     ),
//                   ),
//                   const SizedBox(
//                     height: 10.0,
//                   ),
//                 ]),
//           ),
//           actions: <Widget>[
//             // ElevatedButton(
//             //   onPressed: () {
//             //     setState(() {
//             //       // Dtl.remove(dtl);
//             //       calc();
//             //     });
//             //     Navigator.of(context).pop();
//             //   },
//             //   child: const Text('الغاء'),
//             // ),
//             ElevatedButton(
//               onPressed: () {
//                 setState(() {
//                   GlobalVariables.hdr[0].discP = double.parse(Disc.text);
//                   GlobalVariables.hdr[0].monyCash = double.parse(paid.text);
//                   GlobalVariables.hdr[0].note = HdrNote.text;
//                   GlobalVariables.hdr[0].payKind = selectedPayKind;
//                   GlobalVariables.hdr[0].payKind;

//                   calc();
//                 });
//                 Navigator.of(context).pop();
//               },
//               child: const Text('متابعة'),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 setState(() {
//                   GlobalVariables.hdr[0].docTotal = double.parse(total.text);
//                   GlobalVariables.hdr[0].discP = double.parse(Disc.text);
//                   GlobalVariables.hdr[0].monyCash = double.parse(paid.text);
//                   GlobalVariables.hdr[0].note = HdrNote.text;
//                   calc();
//                 });
//                 final snackBar = SnackBar(
//                   content: const Text('تم الحفظ بنجاح'),
//                   action: SnackBarAction(
//                     label: 'تنبيه',
//                     onPressed: () {},
//                   ),
//                 );
//                 bool result = await InternetConnectionChecker().hasConnection;
//                 if (result == true) {
//                   print("========DeforeDone-====");

//                   try {
//                     final response = await Api.salesInsert(
//                         GlobalVariables.hdr, GlobalVariables.dtl);
//                     if (response[0]["Result"] == "O.K") {
//                       List<PosTblDealersModel> dealerNum;
//                       if (GlobalVariables.hdr[0].dealerId == 0) {
//                         dealerNum = await SQLiteDbProvider.db
//                             .getDealerByIDSqlite(GlobalVariables
//                                 .hdr[0].dealerIDSqlite
//                                 .toString());
//                         setState(() {});
//                         print(dealerNum[0]);
//                       } else {
//                         dealerNum = await SQLiteDbProvider.db.getDealerById(
//                             GlobalVariables.hdr[0].dealerId.toString());
//                         setState(() {});
//                         print(dealerNum[0]);
//                       }
//                       setState(() {
//                         Navigator.pop(context);
//                         showDialog(
//                           context: context,
//                           builder: (BuildContext context) => saveInvoiceDialog(
//                               context: context,
//                               printEvent: () async {
//                                 var userID = GlobalVariables.hdr[0].userCreate;
//                                 var agent = GlobalVariables.hdr[0].agentId;
//                                 var x = await SQLiteDbProvider.db.getMaxCode();
//                                 GlobalVariables.hdr.clear();
//                                 GlobalVariables.dtl.clear();
//                                 PosTblSalesModel hdr1 = PosTblSalesModel(
//                                     serialIdSqlite: x,
//                                     agentId: agent,
//                                     payKind: 1,
//                                     userCreate: userID,
//                                     createDate: DateTime.now().toString(),
//                                     printCount: 0,
//                                     serialID: 0,
//                                     docDate: DateTime.now().toString(),
//                                     docCase: 0,
//                                     docOn: 0,
//                                     docOnID: 0,
//                                     refNo: x.toString());
//                                 GlobalVariables.hdr.add(hdr1);
//                                 Navigator.pop(context);
//                               },
//                               whatsEvent: () async {
//                                 File file = await generatePdfAndsendtowhatsapp(
//                                   DataOfDtl: GlobalVariables.dtl,
//                                   DataOfHdr: GlobalVariables.hdr,
//                                 );
//                                 await WhatsappShare.isInstalled(
//                                         package: Package.whatsapp)
//                                     .then((val) async {
//                                   print("************************");
//                                   print(dealerNum[0].mobile);
//                                   print("************************");

//                                   await WhatsappShare.shareFile(
//                                     phone: '2${dealerNum[0].mobile}',
//                                     filePath: [(file.path)],
//                                   ).catchError((error) {});
//                                 });
//                                 var userID = GlobalVariables.hdr[0].userCreate;
//                                 var agent = GlobalVariables.hdr[0].agentId;
//                                 var x = await SQLiteDbProvider.db.getMaxCode();
//                                 GlobalVariables.hdr.clear();
//                                 GlobalVariables.dtl.clear();
//                                 PosTblSalesModel hdr1 = PosTblSalesModel(
//                                     serialIdSqlite: x,
//                                     agentId: agent,
//                                     payKind: 1,
//                                     userCreate: userID,
//                                     createDate: DateTime.now().toString(),
//                                     printCount: 0,
//                                     serialID: 0,
//                                     docDate: DateTime.now().toString(),
//                                     docCase: 0,
//                                     docOn: 0,
//                                     docOnID: 0,
//                                     refNo: x.toString());
//                                 GlobalVariables.hdr.add(hdr1);
//                                 Navigator.pop(context);
//                               },
//                               finishEvent: () async {
//                                 var userID = GlobalVariables.hdr[0].userCreate;
//                                 var agent = GlobalVariables.hdr[0].agentId;
//                                 var x = await SQLiteDbProvider.db.getMaxCode();
//                                 GlobalVariables.hdr.clear();
//                                 GlobalVariables.dtl.clear();
//                                 PosTblSalesModel hdr1 = PosTblSalesModel(
//                                     serialIdSqlite: x,
//                                     agentId: agent,
//                                     payKind: 1,
//                                     userCreate: userID,
//                                     createDate: DateTime.now().toString(),
//                                     printCount: 0,
//                                     serialID: 0,
//                                     docDate: DateTime.now().toString(),
//                                     docCase: 0,
//                                     docOn: 0,
//                                     docOnID: 0,
//                                     refNo: x.toString());
//                                 GlobalVariables.hdr.add(hdr1);
//                                 Navigator.pop(context);
//                               },
//                               invoiceNum: GlobalVariables.hdr[0].serialIdSqlite
//                                   .toString()),
//                         );

//                         calc();
//                       });
//                       // Alert
//                       //   (
//                       //   context: context,
//                       //   title: "تم بنجاح",
//                       //   desc: "تم الارسال بنجاح",
//                       //   image: Image.asset("assets/images/success.png"),
//                       //   buttons: [
//                       //     DialogButton(
//                       //       child: const Text(
//                       //         "OK",
//                       //         style: TextStyle(
//                       //             color: Colors.white, fontSize: 20),
//                       //       ),
//                       //       onPressed: () => Navigator.pop(context),
//                       //     ),
//                       //   ],
//                       // ).show();
//                     }
//                   } catch (e) {
//                     print(e);
//                   }

//                   // if (response == 200) {
//                   //  GlobalVariables.hdr[0].serialIdSqlite
//                   //   GlobalVariables.hdr[0].dealerId
//                   //  'CREATE TABLE Pos_TblDealers (DealerID INTEGER,StoreId INTEGER,DealerCode TEXT,DealerName TEXT,GlRefID INTEGER,GlRefCode TEXT,DealerCat TEXT,SalPriceID INTEGER,PriceListID INTEGER,AllowCredit INTEGER,CreditLimit NUMERIC,AgentID INTEGER,RegionID INTEGER,Mobile Text,Address Text,Segel Text,TaxCard Text,DealerIDSqlite INTEGER)',

//                   //   GlobalVariables.hdr[0].docTotal =
//                   //       double.parse(controlerTotal.text);
//                   //   GlobalVariables.hdr[0].discP =
//                   //       double.parse(controlerDisc.text);
//                   //   GlobalVariables.hdr[0].monyCash =
//                   //       double.parse(controlerPaid.text);
//                   //   GlobalVariables.hdr[0].note = controlerHdrNote.text;
//                   //   calc();

//                   // ScaffoldMessenger.of(context).showSnackBar(snackBar);
//                   //  }
//                 } else {
//                   int? result = await SQLiteDbProvider.db.saveSalesInv(
//                       hdr: GlobalVariables.hdr[0], dtl: GlobalVariables.dtl);
//                   List<PosTblDealersModel> dealerNum;
//                   if (GlobalVariables.hdr[0].dealerId == 0) {
//                     dealerNum = await SQLiteDbProvider.db.getDealerByIDSqlite(
//                         GlobalVariables.hdr[0].dealerIDSqlite.toString());
//                     print(dealerNum[0].mobile);
//                   } else {
//                     dealerNum = await SQLiteDbProvider.db.getDealerById(
//                         GlobalVariables.hdr[0].dealerId.toString());
//                     print(dealerNum[0].mobile);
//                   }
//                   //   dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdr[0].dealerId.toString());
//                   //   if(dealerNum[0] !=0){

//                   // dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdr[0].dealerId.toString());
//                   //  print(dealerNum[0].mobile);

//                   // } else if (dealerNum == 0){

//                   // dealerNum= await SQLiteDbProvider.db.getDealerSqliteDealerid (GlobalVariables.hdr[0].dealerIDSqlite.toString());
//                   // print(dealerNum[0].mobile);

//                   // }
//                   print(" Result ============== ${result}");
//                   //  if ( result == 1) {
//                   setState(() async {
//                     Navigator.pop(context);
//                     showDialog(
//                       context: context,
//                       builder: (BuildContext context) => saveInvoiceDialog(
//                           context: context,
//                           printEvent: () async {
//                             //  final pdf =  await generatePdfAndPrinting(
//                             //    DataOfDtl: GlobalVariables.dtl,
//                             //       DataOfHdr: GlobalVariables.hdr,
//                             //       );
//                             //   AppNavigator.navigateTo(context, BluPrintPage());
//                             var userID = GlobalVariables.hdr[0].userCreate;
//                             var agent = GlobalVariables.hdr[0].agentId;
//                             var x = await SQLiteDbProvider.db.getMaxCode();
//                             GlobalVariables.hdr.clear();
//                             GlobalVariables.dtl.clear();
//                             PosTblSalesModel hdr1 = PosTblSalesModel(
//                                 serialIdSqlite: x,
//                                 agentId: agent,
//                                 payKind: 1,
//                                 userCreate: userID,
//                                 createDate: DateTime.now().toString(),
//                                 printCount: 0,
//                                 serialID: 0,
//                                 docDate: DateTime.now().toString(),
//                                 docCase: 0,
//                                 docOn: 0,
//                                 docOnID: 0,
//                                 refNo: x.toString());
//                             GlobalVariables.hdr.add(hdr1);
//                             Navigator.pop(context);
//                           },
//                           whatsEvent: () async {
//                             File file = await generatePdfAndsendtowhatsapp(
//                               DataOfDtl: GlobalVariables.dtl,
//                               DataOfHdr: GlobalVariables.hdr,
//                             );
//                             print(" File Name : ${file.path}");
//                             //    print(dealerNum[0].mobile);
//                             await WhatsappShare.isInstalled(
//                                     package: Package.whatsapp)
//                                 .then((val) async {
//                               print(
//                                   "/////////////////////////////////////////////");

//                               print(dealerNum[0].mobile);
//                               print(
//                                   "/////////////////////////////////////////////");

//                               await WhatsappShare.shareFile(
//                                 phone: '2${dealerNum[0].mobile}',
//                                 //  phone: '201200082076',
//                                 filePath: ["${file.path}"],
//                               ).catchError((error) {
//                                 print(error.toString());
//                               });
//                             });
//                             var userID = GlobalVariables.hdr[0].userCreate;
//                             var agent = GlobalVariables.hdr[0].agentId;
//                             var x = await SQLiteDbProvider.db.getMaxCode();
//                             GlobalVariables.hdr.clear();
//                             GlobalVariables.dtl.clear();
//                             PosTblSalesModel hdr1 = PosTblSalesModel(
//                                 serialIdSqlite: x,
//                                 agentId: agent,
//                                 payKind: 1,
//                                 userCreate: userID,
//                                 createDate: DateTime.now().toString(),
//                                 printCount: 0,
//                                 serialID: 0,
//                                 docDate: DateTime.now().toString(),
//                                 docCase: 0,
//                                 docOn: 0,
//                                 docOnID: 0,
//                                 refNo: x.toString());
//                             GlobalVariables.hdr.add(hdr1);
//                             Navigator.pop(context);
//                           },
//                           finishEvent: () async {
//                             var userID = GlobalVariables.hdr[0].userCreate;
//                             var agent = GlobalVariables.hdr[0].agentId;
//                             var x = await SQLiteDbProvider.db.getMaxCode();
//                             GlobalVariables.hdr.clear();
//                             GlobalVariables.dtl.clear();
//                             PosTblSalesModel hdr1 = PosTblSalesModel(
//                                 serialIdSqlite: x,
//                                 agentId: agent,
//                                 payKind: 1,
//                                 userCreate: userID,
//                                 createDate: DateTime.now().toString(),
//                                 printCount: 0,
//                                 serialID: 0,
//                                 docDate: DateTime.now().toString(),
//                                 docCase: 0,
//                                 docOn: 0,
//                                 docOnID: 0,
//                                 refNo: x.toString());
//                             GlobalVariables.hdr.add(hdr1);
//                             Navigator.pop(context);
//                           },
//                           invoiceNum:
//                               GlobalVariables.hdr[0].serialIdSqlite.toString()),
//                     );

//                     calc();
//                   });
//                   //   }
//                   // }else {
//                   //   print("Wrong happen");

//                   // }
//                 }

//                 Navigator.pop(context);
//               },
//               child: const Text('حفظ'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   ExecuteGetItemByBarCode() async {
//     await Permission.camera.request();
//     String? barcode = await scanner.scan();
//     if (barcode != null) {
//       List<PosTblBarcodeDtl> item_1 =
//           await SQLiteDbProvider.db.getItemByBarcode(barcode);
//       List<SCTblItemsModel> item =
//           await SQLiteDbProvider.db.getItemByID(item_1[0].itemId);
//       addItemToGrid(
//           item[0], item_1[0].unitId, item_1[0].codeDtl, item_1[0].barcode);
//     }
//   }

//   @override
//   Future<List<SCTblItemsModel>> ExecuteGetItemByName(String itemname) async {
//     return await SQLiteDbProvider.db.getItemByName(itemname);
//   }

//   @override
//   Future<List<PosTblDealersModel>> executeGetDealerByName(
//       String dealername) async {
//     return await SQLiteDbProvider.db.getDealerByName(dealername);
//   }
// }
