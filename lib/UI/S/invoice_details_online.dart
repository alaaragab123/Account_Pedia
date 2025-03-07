// import 'package:awesome_dialog/awesome_dialog.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/widgets.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
// import '../../core/utils/functions/backPage.dart';
// import '../../core/utils/network/cache_helper.dart';
// // نموذج SalesModel
// import 'dart:async';
//
// // 'package:qrscan/qrscan.dart' as scanner;
// import 'dart:io';
//
// //import 'package:awesome_dialog/awesome_dialog.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
// import 'package:flutter_typeahead/flutter_typeahead.dart';
// import 'package:internet_connection_checker/internet_connection_checker.dart';
//
// //import 'package:my_car_wash/screens/bluetooth_screen_3.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/pos_prices_model.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemprices_model.dart';
// import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemstocks_model.dart';
// import 'package:pediaPOS/Data/Models/dealersBalance_model.dart';
// import 'package:pediaPOS/UI/Sales/return_invoice_bluetoth.dart';
//
// // import 'package:path_provider/path_provider.dart';
// // import 'package:pediaPOS/UI/Invoice_Design_Model/InvoiceDesign.dart';
// // import 'package:pediaPOS/Data/components/navigator.dart';
// // import 'package:pediaPOS/UI/Pdf/Pdf_api.dart';
// // import 'package:pediaPOS/UI/Pdf/generate_Pdf_api.dart';
// // import 'package:pediaPOS/UI/PrinterPage/Blu-Print-Page.dart';
// //import 'package:pediaPOS/UI/PrinterPage/Blu-Print-Page.dart';
// import 'package:pediaPOS/UI/homeNew.dart';
// import 'package:pediaPOS/bluetooth_module/blue_tooth_scanner.dart';
// import 'package:pediaPOS/core/utils/network/cache_helper.dart';
// import 'package:pediaPOS/core/utils/network/sqlite.dart';
// import 'package:pediaPOS/myjob/item_design_begin.dart';
//
// // import 'package:rflutter_alert/rflutter_alert.dart';
// // import 'package:provider/provider.dart';
// import 'package:tafqit/tafqit.dart';
//
// // import 'package:url_launcher/url_launcher.dart';
// import 'package:whatsapp_share/whatsapp_share.dart';
//
// import '../../Data/API_Methods/sales_data.dart';
// import '../../Data/Models/SQLiteModels/fill_search_model.dart';
// import '../../Data/Models/SQLiteModels/pos_tblbarcodedtl.dart';
// import '../../Data/Models/SQLiteModels/pos_tbldealers_model.dart';
// import '../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
// import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
// import '../../Data/Models/SQLiteModels/sc_tblitems_model.dart';
// import '../../Data/Models/agent_model.dart';
//
// // import '../../Data/Provider/user_provider.dart';
// import '../../Globals/GlobalVariables.dart';
// import '../../core/utils/shared_widgets/confirmation_dialog.dart';
// import '../Pdf/New_GeneratePdf.dart';
// import '../Sales/return_invoice.dart';
//
// class InvoiceDetails extends StatefulWidget {
//   var serialId;
//   var dealerName;
//   var disc;
//   var docNetPrice;
//   var date;
//   var agent;
//
//   InvoiceDetails({this.serialId,this.dealerName,this.disc,this.docNetPrice,this.date,this.agent});
//   @override
//   InvoiceDetailsState createState() => InvoiceDetailsState();
// }
//
// class InvoiceDetailsState extends State<InvoiceDetails> {
//
//   List<dynamic> salesList = []; // قائمة الفواتير الكاملة
//   List<dynamic> filteredSalesList = []; // قائمة الفواتير المفلترة
//   bool isLoading = true;
//   var salee;
//
//   double totalNetPrice = 0.0; // إجمالي المبيعات
//   double totalDiscount = 0.0; // إجمالي الخصومات;
//   var serialId;
//
//   var Api = SalesData();
//
//   var controlerItemName = TextEditingController();
//   var controlerDealerName = TextEditingController();
//   var controlerDealerCat = TextEditingController();
//
//   var controlerDealerBalance = TextEditingController();
//
//   var controlerItemPrice = TextEditingController();
//   var controlerQuantity = TextEditingController();
//   var controlerTotalPrice = TextEditingController();
//   var controlerDiscVal = TextEditingController();
//   var controlerDiscPer = TextEditingController();
//   var controlerNote = TextEditingController();
//   var controlerTotal = TextEditingController();
//   var controlerDisc = TextEditingController();
//   var controlerPaid = TextEditingController();
//   var controlerRest = TextEditingController();
//   var controlerHdrNote = TextEditingController();
//   var controlerPriceId = TextEditingController();
//   late int selectedPayKind;
//   PayKind? _payKind;
//   bool? paykindchecker;
//   var tafqit = Tafqit();
//
//
//   double netTot = 0;
//   Future<void> calc() async {
//     GlobalVariables.hdrReturn[0].qnt = 0;
//     netTot = 0;
//     for (var i = 0; i < GlobalVariables.dtlReturn.length; i++) {
//       GlobalVariables.dtlReturn[i].recId = i + 1;
//       GlobalVariables.hdrReturn[0].qnt += GlobalVariables.dtlReturn[i].quantity;
//       GlobalVariables.dtlReturn[i].totalCost = GlobalVariables.dtlReturn[i].itemCost *
//           GlobalVariables.dtlReturn[i].quantity *
//           GlobalVariables.dtlReturn[i].convParm;
//       GlobalVariables.dtlReturn[i].totalPrice =
//           GlobalVariables.dtlReturn[i].itemPrice * GlobalVariables.dtlReturn[i].quantity;
//       GlobalVariables.dtlReturn[i].taxDtlval1 = ((GlobalVariables.dtlReturn[i].totalPrice -
//           (GlobalVariables.dtlReturn[i].totalPrice *
//               GlobalVariables.dtlReturn[i].discPDtl /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl -
//           ((GlobalVariables.dtlReturn[i].totalPrice -
//               (GlobalVariables.dtlReturn[i].totalPrice *
//                   GlobalVariables.dtlReturn[i].discPDtl /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl) *
//               GlobalVariables.dtlReturn[i].discPDtl2 /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl2 -
//           ((GlobalVariables.dtlReturn[i].totalPrice -
//               (GlobalVariables.dtlReturn[i].totalPrice *
//                   GlobalVariables.dtlReturn[i].discPDtl /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl -
//               ((GlobalVariables.dtlReturn[i].totalPrice -
//                   (GlobalVariables.dtlReturn[i].totalPrice *
//                       GlobalVariables.dtlReturn[i].discPDtl /
//                       100) +
//                   GlobalVariables.dtlReturn[i].totAddDtl) *
//                   GlobalVariables.dtlReturn[i].discPDtl2 /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl2) *
//               GlobalVariables.dtlReturn[i].discPDtl3 /
//               100) -
//           GlobalVariables.dtlReturn[i].discvDtl -
//           GlobalVariables.dtlReturn[i].totDiscDtl +
//           GlobalVariables.dtlReturn[i].totAddDtl3) *
//           (GlobalVariables.dtlReturn[i].taxDtl1 / 100));
//
//       GlobalVariables.dtlReturn[i].taxDtlval2 = ((GlobalVariables.dtlReturn[i].totalPrice -
//           (GlobalVariables.dtlReturn[i].totalPrice *
//               GlobalVariables.dtlReturn[i].discPDtl /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl -
//           ((GlobalVariables.dtlReturn[i].totalPrice -
//               (GlobalVariables.dtlReturn[i].totalPrice *
//                   GlobalVariables.dtlReturn[i].discPDtl /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl) *
//               GlobalVariables.dtlReturn[i].discPDtl2 /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl2 -
//           ((GlobalVariables.dtlReturn[i].totalPrice -
//               (GlobalVariables.dtlReturn[i].totalPrice *
//                   GlobalVariables.dtlReturn[i].discPDtl /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl -
//               ((GlobalVariables.dtlReturn[i].totalPrice -
//                   (GlobalVariables.dtlReturn[i].totalPrice *
//                       GlobalVariables.dtlReturn[i].discPDtl /
//                       100) +
//                   GlobalVariables.dtlReturn[i].totAddDtl) *
//                   GlobalVariables.dtlReturn[i].discPDtl2 /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl2) *
//               GlobalVariables.dtlReturn[i].discPDtl3 /
//               100) -
//           GlobalVariables.dtlReturn[i].discvDtl -
//           GlobalVariables.dtlReturn[i].totDiscDtl +
//           GlobalVariables.dtlReturn[i].totAddDtl3) *
//           (GlobalVariables.dtlReturn[i].taxDtl2 / 100));
//
//       GlobalVariables.dtlReturn[i].taxDtlval3 = ((((GlobalVariables.dtlReturn[i].totalPrice -
//           (GlobalVariables.dtlReturn[i].totalPrice *
//               GlobalVariables.dtlReturn[i].discPDtl /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl -
//           ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) *
//               GlobalVariables.dtlReturn[i].discPDtl2 /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl2 -
//           ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl - ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) * GlobalVariables.dtlReturn[i].discPDtl2 / 100) + GlobalVariables.dtlReturn[i].totAddDtl2) *
//               GlobalVariables.dtlReturn[i].discPDtl3 /
//               100) -
//           GlobalVariables.dtlReturn[i].discvDtl -
//           GlobalVariables.dtlReturn[i].totDiscDtl +
//           GlobalVariables.dtlReturn[i].totAddDtl3) +
//           ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl - ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) + GlobalVariables.dtlReturn[i].discPDtl2 / 100) + GlobalVariables.dtlReturn[i].totAddDtl2 - ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl - ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) * GlobalVariables.dtlReturn[i].discPDtl2 / 100) + GlobalVariables.dtlReturn[i].totAddDtl2) * GlobalVariables.dtlReturn[i].discPDtl3 / 100) - GlobalVariables.dtlReturn[i].discvDtl - GlobalVariables.dtlReturn[i].totDiscDtl + GlobalVariables.dtlReturn[i].totAddDtl3) *
//               (GlobalVariables.dtlReturn[i].taxDtl1 / 100))) +
//           (((GlobalVariables.dtlReturn[i].totalPrice -
//               (GlobalVariables.dtlReturn[i].totalPrice *
//                   GlobalVariables.dtlReturn[i].discPDtl /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl -
//               ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) *
//                   GlobalVariables.dtlReturn[i].discPDtl2 /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl2 -
//               ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl - ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) * GlobalVariables.dtlReturn[i].discPDtl2 / 100) + GlobalVariables.dtlReturn[i].totAddDtl2) *
//                   GlobalVariables.dtlReturn[i].discPDtl3 /
//                   100) -
//               GlobalVariables.dtlReturn[i].discvDtl -
//               GlobalVariables.dtlReturn[i].totDiscDtl +
//               GlobalVariables.dtlReturn[i].totAddDtl3) +
//               ((GlobalVariables.dtlReturn[i].totalPrice -
//                   (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) +
//                   GlobalVariables.dtlReturn[i].totAddDtl -
//                   ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) * GlobalVariables.dtlReturn[i].discPDtl2 / 100) +
//                   GlobalVariables.dtlReturn[i].totAddDtl2 -
//                   ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl - ((GlobalVariables.dtlReturn[i].totalPrice - (GlobalVariables.dtlReturn[i].totalPrice * GlobalVariables.dtlReturn[i].discPDtl / 100) + GlobalVariables.dtlReturn[i].totAddDtl) * GlobalVariables.dtlReturn[i].discPDtl2 / 100) + GlobalVariables.dtlReturn[i].totAddDtl2) * GlobalVariables.dtlReturn[i].discPDtl3 / 100) -
//                   GlobalVariables.dtlReturn[i].discvDtl -
//                   GlobalVariables.dtlReturn[i].totDiscDtl +
//                   GlobalVariables.dtlReturn[i].totAddDtl3) *
//                   (GlobalVariables.dtlReturn[i].taxDtl1 / 100))))) *
//           (GlobalVariables.dtlReturn[i].taxDtl3 / 100));
//
//       GlobalVariables.dtlReturn[i].netPrice = GlobalVariables.dtlReturn[i].totalPrice -
//           (GlobalVariables.dtlReturn[i].totalPrice *
//               GlobalVariables.dtlReturn[i].discPDtl /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl -
//           ((GlobalVariables.dtlReturn[i].totalPrice -
//               (GlobalVariables.dtlReturn[i].totalPrice *
//                   GlobalVariables.dtlReturn[i].discPDtl /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl) *
//               GlobalVariables.dtlReturn[i].discPDtl2 /
//               100) +
//           GlobalVariables.dtlReturn[i].totAddDtl2 -
//           ((GlobalVariables.dtlReturn[i].totalPrice -
//               (GlobalVariables.dtlReturn[i].totalPrice *
//                   GlobalVariables.dtlReturn[i].discPDtl /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl -
//               ((GlobalVariables.dtlReturn[i].totalPrice -
//                   (GlobalVariables.dtlReturn[i].totalPrice *
//                       GlobalVariables.dtlReturn[i].discPDtl /
//                       100) +
//                   GlobalVariables.dtlReturn[i].totAddDtl) *
//                   GlobalVariables.dtlReturn[i].discPDtl2 /
//                   100) +
//               GlobalVariables.dtlReturn[i].totAddDtl2) *
//               GlobalVariables.dtlReturn[i].discPDtl3 /
//               100) -
//           GlobalVariables.dtlReturn[i].discvDtl -
//           //  GlobalVariables.dtlReturn[i].totDiscDtl +
//           GlobalVariables.dtlReturn[i].totAddDtl3 +
//           GlobalVariables.dtlReturn[i].taxDtlval1 -
//           GlobalVariables.dtlReturn[i].taxDtlval2 +
//           GlobalVariables.dtlReturn[i].taxDtlval3;
//
//       netTot += GlobalVariables.dtlReturn[i].totalPrice;
//     }
//     double totItemDisc = 0;
//     for (var i = 0; i < GlobalVariables.dtlReturn.length; i++) {
//       GlobalVariables.dtlReturn[i].totDiscDtl =
//           ((GlobalVariables.dtlReturn[i].discPDtl * netTot) / 100) +
//               GlobalVariables.dtlReturn[i].discvDtl;
//       totItemDisc += GlobalVariables.dtlReturn[i].totDiscDtl;
//     }
//     GlobalVariables.hdrReturn[0].totItemDisc = totItemDisc;
//     if (GlobalVariables.hdrReturn.isEmpty) {
//       GlobalVariables.hdrReturn.add(PosTblSalesModel(
//           serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(2)));
//     }
//     GlobalVariables.hdrReturn[0].docTotal = netTot;
//     GlobalVariables.hdrReturn[0].docNetPrice =
//         (netTot - (netTot * GlobalVariables.hdrReturn[0].discP / 100)) - totItemDisc;
//     int x = GlobalVariables.hdrReturn[0].docNetPrice.toInt();
//     int? y = int.tryParse(GlobalVariables.hdrReturn[0].docNetPrice
//         .toStringAsFixed(2)
//         .split('.')[1]) ??
//         0;
//     GlobalVariables.hdrReturn[0].tafqeet = tafqit.tafqitNumberWithParts(
//         listOfNumberAndParts: [x, y],
//         tafqitUnitCode: TafqitUnitCode.egyptianPound)!;
//   }
//   @override
//   void initState() {
//     super.initState();
//     // تحميل جميع الفواتير عند بدء التطبيق بدون أي تاريخ
//     serialId = widget.serialId;
//     print(serialId);
//     print(filteredSalesList);
//     getSalesBillDtl();
//
//   }
//
//   // جلب جميع الفواتير
//   Future<void> getSalesBillDtl() async {
//     String? conn = CacheHelper.getData(key: "Conn_str");
//     if (conn == null) {
//       setState(() {
//         isLoading = false;
//       });
//       throw Exception("Connection string not found!");
//     }
//
//     String url = "http://207.180.213.98:80/api/Select?proName=Api_SalesBillDtl&Params=[{    \"NserialID\" : \"${widget.serialId}\" }]&Constr=$conn";
//
//     try {
//       var response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         setState(() {
//           salesList = jsonDecode(response.body); // حفظ جميع الفواتير
//           filteredSalesList = List.from(salesList); // الإعداد لعرض جميع الفواتير في البداية
//           print(filteredSalesList);
//           print(salesList.length);
//         });
//       } else {
//         print("Failed to fetch data: ${response.statusCode}");
//       }
//     } catch (e) {
//       print("Error: $e");
//     }
//   }
//
//
//
//   // تصفية الفواتير بناءً على الحقل المُحدد
//
//
//   // حساب الإجماليات
//
//   // تحديد التاريخ
//   Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
//     DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime.now(),
//     );
//     if (pickedDate != null) {
//       setState(() {
//         controller.text = DateFormat('MM-dd-yyyy').format(pickedDate);
//       });
//     }
//   }
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Color(0xff415769),
//         title: Text("تفاصيل فاتورة المبيعات", style: TextStyle(fontSize: 14.5, color: Colors.white, fontWeight: FontWeight.w500)),
//         centerTitle: true,
//         actions: [
//           IconButton(onPressed: ()async{
//
//             if (GlobalVariables.hdrReturn.isEmpty) {
//               PosTblSalesModel hdr1 = PosTblSalesModel(
//                   serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(4));
//               GlobalVariables.hdrReturn.add(hdr1);
//             }
//             PosTblSalesModel hdr = GlobalVariables.hdrReturn[0];
//             controlerTotal.text = hdr.docTotal.toString();
//             controlerDisc.text = hdr.discP.toString();
//             controlerPaid.text = hdr.monyCash.toString();
//             controlerRest.text = (hdr.docNetPrice - hdr.monyCash).toString();
//             controlerDealerName.text = hdr.dealerName;
//             selectedPayKind = hdr.payKind;
//             showDialog(
//                 context: context,
//                 builder: (BuildContext context) =>
//                     StatefulBuilder(
//                         builder: (context, StateSetter setState) =>
//                             AlertDialog(
//                               shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(0)),
//                               content: SingleChildScrollView(
//                                 child: Column(
//                                     mainAxisSize: MainAxisSize.min,
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: <Widget>[
//                                       Row(
//                                         children: <Widget>[
//
//                                           const Text(
//                                             'اجل',
//                                             style: TextStyle(
//                                                 fontSize: 14,
//                                                 fontWeight: FontWeight.w500,fontFamily: "alex"),
//                                           ),
//                                           Expanded(
//                                             flex: 1,
//                                             child: Radio(
//                                               activeColor: Colors.blue,
//                                               value: PayKind.visa,
//                                               groupValue: _payKind,
//                                               onChanged: (PayKind? value) {
//                                                 setState(
//                                                       () {
//                                                     paykindchecker = true;
//                                                     _payKind = value;
//                                                     GlobalVariables.hdrReturn[0].payKind = 5;
//                                                     selectedPayKind = 5;
//                                                     print(
//                                                         "PayKind Value :  ${GlobalVariables.hdrReturn[0].payKind}");
//                                                   },
//                                                 );
//                                               },
//                                             ),
//                                           ),
//                                           const Text(
//                                             'بطاقة',
//                                             style: TextStyle(
//                                                 fontSize: 14,
//                                                 fontWeight: FontWeight.w500,fontFamily: "alex"),
//                                           ),
//
//                                           Expanded(
//                                             flex: 1,
//                                             child: Radio(
//                                               activeColor: Colors.blue,
//                                               value: PayKind.agel,
//                                               groupValue: _payKind,
//                                               onChanged: (PayKind? value) {
//                                                 setState(
//                                                       () {
//                                                     paykindchecker = false;
//
//                                                     _payKind = value;
//                                                     GlobalVariables.hdrReturn[0].payKind = 2;
//                                                     selectedPayKind = 2;
//                                                   },
//                                                 );
//                                               },
//                                             ),
//                                           ),
//                                           const Text(
//                                             'نقدي',
//                                             style: TextStyle(
//                                                 fontSize: 14,
//                                                 fontWeight: FontWeight.w500,fontFamily: "alex"),
//                                           ),
//
//                                           Expanded(
//                                             flex: 1,
//                                             child: Radio(
//                                               activeColor: Colors.blue,
//                                               value: PayKind.cash,
//                                               groupValue: _payKind,
//                                               onChanged: (PayKind? value) {
//                                                 setState(() {
//                                                   paykindchecker = false;
//
//                                                   _payKind = value;
//                                                   GlobalVariables.hdrReturn[0].payKind = 1;
//                                                   selectedPayKind = 1;
//                                                 });
//                                               },
//                                             ),
//                                           ),
//
//                                         ],
//                                       ),
//                                       const SizedBox(
//                                         height: 10.0,
//                                       ),
//                                       SizedBox(
//                                         child: SingleChildScrollView(
//                                           scrollDirection: Axis.vertical,
//                                           padding: EdgeInsets.only(
//                                               top: 10, bottom: 10),
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment
//                                                 .end,
//                                             children: [
//                                               const Text(
//                                                 "الإجمالي",
//                                                 style: TextStyle(fontSize: 13,
//                                                     fontFamily: "alex"),),
//                                               const SizedBox(
//                                                 height: 12.0,
//                                               ),
//                                               Container(
//                                                   height: 45,
//                                                   width: double.infinity,
//                                                   padding: const EdgeInsets.all(
//                                                       12.0),
//                                                   decoration: BoxDecoration(
//                                                     border: Border.all(
//                                                         color: Colors.black54,
//                                                         width: 0.5),
//                                                     borderRadius: const BorderRadius
//                                                         .all(Radius.circular(
//                                                         5.0) //                 <--- border radius here
//                                                     ),
//                                                   ),
//                                                   child: Text(
//
//                                                       GlobalVariables.hdrReturn[0]
//                                                           .docTotal
//                                                           .toString())),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(
//                                         height: 12.0,
//                                       ),
//                                       SizedBox(
//
//                                           child: SingleChildScrollView(
//                                             child: Column(
//                                               crossAxisAlignment: CrossAxisAlignment
//                                                   .end,
//                                               children: [
//                                                 const Text(
//
//                                                   "الخصم",
//                                                   style: TextStyle(
//                                                       fontFamily: "alex",
//                                                       fontSize: 13),),
//                                                 const SizedBox(
//                                                   height: 12.0,
//                                                 ),
//
//                                                 Container(
//                                                   child: Focus(
//                                                     child: TextField(
//                                                       controller: controlerDisc,
//
//                                                       showCursor: false,
//                                                       style: TextStyle(
//                                                           fontFamily: "alex",
//                                                           fontSize: 13),
//                                                       keyboardType: TextInputType
//                                                           .number,
//                                                       onTap: () =>
//                                                       controlerDisc.selection =
//                                                           TextSelection(
//                                                               baseOffset: 0,
//                                                               extentOffset: controlerDisc
//                                                                   .value.text
//                                                                   .length),
//                                                       onChanged: (text) {
//                                                         setState(() {
//                                                           GlobalVariables.hdrReturn[0]
//                                                               .discP =
//                                                               double.parse(text);
//                                                         });
//                                                       },
//                                                       decoration: InputDecoration(
//                                                           prefixIcon: Icon(
//                                                               Icons.percent),
//                                                           isCollapsed: true,
//                                                           contentPadding: EdgeInsets
//                                                               .symmetric(
//                                                               vertical: 10,
//                                                               horizontal: 5),
//                                                           enabledBorder: OutlineInputBorder(
//                                                               borderSide: BorderSide(
//                                                                   color: Colors
//                                                                       .black54,
//                                                                   width: 0.5)
//                                                           ),
//                                                           focusedBorder: OutlineInputBorder(
//                                                               borderSide: BorderSide(
//                                                                   color: Colors
//                                                                       .black54,
//                                                                   width: 0.5)
//
//                                                           )
//
//                                                       ),
//
//                                                     ),
//                                                     onFocusChange: (hasFocus) {
//                                                       if (hasFocus == false) {
//                                                         FocusScope.of(context)
//                                                             .unfocus();
//                                                         calc();
//                                                       }
//                                                     },
//                                                   ),
//                                                 )
//                                               ],
//                                             ),
//                                           )
//                                       ),
//                                       const SizedBox(
//                                         height: 20.0,
//                                       ),
//                                       paykindchecker == true
//                                           ? SizedBox(
//                                         child: SingleChildScrollView(
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment
//                                                 .start,
//
//                                             children: [
//                                               const Text(
//
//                                                 "المدفوع",
//                                                 style: TextStyle(fontSize: 13,
//                                                     fontFamily: "alex"),),
//                                               const SizedBox(
//                                                 height: 12.0,
//                                               ),
//                                               Focus(
//                                                 child: TextField(
//                                                   controller: controlerPaid,
//
//
//                                                   showCursor: false,
//                                                   keyboardType:
//                                                   TextInputType.number,
//                                                   onTap: () =>
//                                                   controlerPaid.selection =
//                                                       TextSelection(
//                                                           baseOffset: 0,
//                                                           extentOffset:
//                                                           controlerPaid
//                                                               .value
//                                                               .text
//                                                               .length),
//                                                   onChanged: (text) {
//                                                     setState(() {
//                                                       GlobalVariables
//                                                           .hdrReturn[0].monyCash =
//                                                           double.parse(text);
//                                                     });
//                                                   },
//                                                   decoration: const InputDecoration(
//                                                       contentPadding: EdgeInsets
//                                                           .symmetric(vertical: 10,
//                                                           horizontal: 5),
//                                                       isCollapsed: true,
//                                                       enabledBorder: OutlineInputBorder(
//                                                           borderSide: BorderSide(
//                                                               color: Colors.black54,
//                                                               width: 0.5)
//                                                       ),
//                                                       focusedBorder: OutlineInputBorder(
//                                                           borderSide: BorderSide(
//                                                               color: Colors.black54,
//                                                               width: 0.5)
//
//
//                                                       )
//                                                   ),
//                                                 ),
//                                                 onFocusChange: (hasFocus) {
//                                                   if (hasFocus == false) {
//                                                     FocusScope.of(context)
//                                                         .unfocus();
//                                                   }
//                                                 },
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       )
//                                           : const SizedBox(
//                                         height: 0.0,
//                                       ),
//                                       const SizedBox(
//                                         height: 20.0,
//                                       ),
//                                       paykindchecker == true
//                                           ? SizedBox(
//                                         child: SingleChildScrollView(
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment
//                                                 .start,
//
//                                             children: [
//                                               const Text(
//
//                                                 "الباقي",
//                                                 style: TextStyle(fontSize: 13,
//                                                     fontFamily: "alex"),),
//                                               const SizedBox(
//                                                 height: 12.0,
//                                               ),
//                                               Container(
//                                                   height: 45,
//                                                   width: double.infinity,
//                                                   padding:
//                                                   const EdgeInsets.symmetric(
//                                                       vertical: 10, horizontal: 5),
//                                                   decoration: BoxDecoration(
//                                                     border: Border.all(
//                                                         color: Colors.black54,
//                                                         width: 0.5),
//                                                     borderRadius: const BorderRadius
//                                                         .all(Radius.circular(
//                                                         5.0) //                 <--- border radius here
//                                                     ),
//                                                   ),
//                                                   child: Text(
//
//
//                                                       (GlobalVariables.hdrReturn[0]
//                                                           .docNetPrice -
//                                                           GlobalVariables
//                                                               .hdrReturn[0]
//                                                               .monyCash)
//                                                           .toStringAsFixed(2))),
//                                             ],
//                                           ),
//                                         ),
//                                       )
//                                           : const SizedBox(
//                                         height: 0.0,
//                                       ),
//                                       const SizedBox(
//                                         height: 20.0,
//                                       ),
//                                       Row(children: [
//                                         Expanded(
//                                           child: TypeAheadField<PosTblDealersModel>(
//                                             hideOnEmpty: true,
//                                             hideOnSelect: true,
//                                             hideWithKeyboard: true,
//                                             hideOnUnfocus: true,
//                                             controller: controlerDealerName,
//                                             suggestionsCallback: (pattern) async {
//                                               if (pattern.length > 1) {
//                                                 return await SQLiteDbProvider.db
//                                                     .getDealerByName(pattern);
//                                               } else {
//                                                 return [];
//                                               }
//                                             },
//                                             builder: (context, controller,
//                                                 focusNode) {
//                                               return SingleChildScrollView(
//                                                   child: Column(
//                                                     crossAxisAlignment: CrossAxisAlignment
//                                                         .end,
//                                                     children: [
//                                                       Text('اسم العميل',
//                                                         style: TextStyle(
//                                                             fontSize: 13,
//                                                             fontFamily: "alex"),),
//                                                       SizedBox(height: 12,),
//                                                       TextFormField(
//
//                                                           controller: controller,
//                                                           focusNode: focusNode,
//                                                           autofocus: false,
//                                                           style: TextStyle(
//                                                               fontSize: 13),
//                                                           decoration: const InputDecoration(
//                                                               isCollapsed: true,
//                                                               contentPadding: EdgeInsets
//                                                                   .symmetric(
//                                                                   vertical: 10,
//                                                                   horizontal: 5),
//                                                               enabledBorder: OutlineInputBorder(
//                                                                   borderSide: BorderSide(
//                                                                       color: Colors
//                                                                           .black54,
//                                                                       width: 0.5)
//                                                               ),
//                                                               focusedBorder: OutlineInputBorder(
//                                                                   borderSide: BorderSide(
//                                                                       color: Colors
//                                                                           .black54,
//                                                                       width: 0.5)
//                                                               )
//                                                           )),
//                                                     ],
//                                                   )
//                                               );
//                                             },
//                                             itemBuilder: (context, dealer) {
//                                               final x = dealer;
//                                               return ListTile(
//                                                 title: Text(x.dealerName),
//                                               );
//                                             },
//                                             onSelected: (dealer) async {
//                                               setState(() {
//                                                 controlerDealerName.text =
//                                                     dealer.dealerName;
//                                                 FocusScope.of(context).unfocus();
//                                                 GlobalVariables.hdrReturn[0].dealerId =
//                                                     dealer.dealerID;
//                                                 GlobalVariables.hdrReturn[0]
//                                                     .dealerIDSqlite =
//                                                     dealer.dealerIDSqlite;
//                                                 GlobalVariables.hdrReturn[0].dealerName =
//                                                     dealer.dealerName;
//                                                 GlobalVariables.defaultPriceId =
//                                                     dealer.priceListID;
//                                               });
//                                             },
//                                           ),
//                                         ),
//                                       ]),
//                                       const SizedBox(
//                                         height: 20.0,
//                                       ),
//                                       SizedBox(
//                                         child: SingleChildScrollView(
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment
//                                                 .start,
//
//                                             children: [
//                                               const Text(
//
//                                                   "ملاحظات",
//                                                   style: TextStyle(fontSize: 13,
//                                                       fontFamily: "alex")),
//                                               const SizedBox(
//                                                 height: 12.0,
//                                               ),
//                                               TextFormField(
//                                                 controller: controlerHdrNote,
//
//                                                 decoration: InputDecoration(
//                                                     isCollapsed: true,
//                                                     contentPadding: EdgeInsets
//                                                         .symmetric(vertical: 10,
//                                                         horizontal: 5),
//                                                     enabledBorder: OutlineInputBorder(
//                                                         borderSide: BorderSide(
//                                                             color: Colors.black54,
//                                                             width: 0.5)
//                                                     ),
//                                                     focusedBorder: OutlineInputBorder(
//                                                         borderSide: BorderSide(
//                                                             color: Colors.black54,
//                                                             width: 0.5)
//                                                     )),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(
//                                         height: 10.0,
//                                       ),
//                                     ]),
//                               ),
//                               actions: <Widget>[
//                                 // ElevatedButton(
//                                 //   onPressed: () {
//                                 //     setState(() {
//                                 //       // Dtl.remove(dtl);
//                                 //       calc();
//                                 //     });
//                                 //     Navigator.of(context).pop();
//                                 //   },
//                                 //   child: const Text('الغاء'),
//                                 // ),
//                                 ElevatedButton(
//                                   style: ElevatedButton.styleFrom(
//                                       backgroundColor: Color(0xff009579),
//                                       shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(5)
//                                       )
//                                   ),
//                                   onPressed: () async {
//                                     setState(() {
//                                       GlobalVariables.hdrReturn[0].discP =
//                                           double.parse(controlerDisc.text);
//                                       GlobalVariables.hdrReturn[0].monyCash =
//                                           double.parse(controlerPaid.text);
//                                       GlobalVariables.hdrReturn[0].note =
//                                           controlerHdrNote.text;
//                                       GlobalVariables.hdrReturn[0].payKind =
//                                           selectedPayKind;
//                                       GlobalVariables.hdrReturn[0].payKind;
//
//                                       calc();
//                                     });
//                                     var a = await SQLiteDbProvider.db.readTableData(
//                                         "SELECT * FROM SC_TblItemStocks");
//                                     print(a);
//
//                                     Navigator.of(context).pop();
//                                   },
//                                   child: const Text('متابعة', style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 14,
//                                       fontFamily: "alex",
//                                       fontWeight: FontWeight.w400)),
//                                 ),
//                                 ElevatedButton(
//                                   style: ElevatedButton.styleFrom(
//                                       backgroundColor: Color(0xff5D8AA8),
//                                       shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(5)
//                                       )
//                                   ),
//                                   onPressed: () async {
//                                     if (GlobalVariables.hdrReturn.isNotEmpty &&
//                                         GlobalVariables.dtlReturn.isNotEmpty &&
//                                         GlobalVariables.hdrReturn[0].dealerId != null) {
//                                       double invoiceAmount = double.parse(controlerTotal.text);
//                                       var rest = GlobalVariables.hdrReturn[0]
//                                           .docNetPrice -
//                                           GlobalVariables
//                                               .hdrReturn[0]
//                                               .monyCash;
//                                       int dealerId = GlobalVariables.hdrReturn[0].dealerId ?? 0; // استخدام 0 كقيمة افتراضية
//
//                                       List<DealersBalanceModel> dealerBalance = await SQLiteDbProvider.db
//                                           .getDealersBalanceByDealerId(dealerId);
//                                       List<PosTblDealersModel> dealerData = await SQLiteDbProvider.db
//                                           .getDealerById(dealerId.toString());
//
//
//                                       double currentBalance = dealerBalance[0].balance;
//
//
//                                       double creditLimit = dealerBalance[0].creditLimit;
//                                       print('/////${dealerData[0].allowCredit}/////////');
//
//                                       if (GlobalVariables.hdrReturn[0].payKind == 2 && dealerData[0].allowCredit == false) {
//
//                                         showDialog(
//                                           context: context,
//                                           builder: (BuildContext context) {
//                                             return AlertDialog(
//                                               title: Text("تنبيه"),
//                                               content: Text("لا يوجد لك سماحية التعامل بالاجل "),
//                                               actions: [
//                                                 TextButton(
//                                                   onPressed: () {
//                                                     Navigator.pop(context);
//                                                   },
//                                                   child: Text("موافق"),
//                                                 ),
//                                               ],
//                                             );
//                                           },
//                                         );
//                                         return; //
//                                       }
//                                       else if (GlobalVariables.hdrReturn[0].payKind == 2 && (currentBalance + rest) > creditLimit) {
//
//                                         showDialog(
//                                           context: context,
//                                           builder: (BuildContext context) {
//                                             return AlertDialog(
//                                               title: Text("تنبيه"),
//                                               content: Text("لا يمكن إنشاء الفاتورة اجل لان الرصيد الحالي للعميل يتجاوز الحد الائتماني."),
//                                               actions: [
//                                                 TextButton(
//                                                   onPressed: () {
//                                                     Navigator.pop(context);
//                                                   },
//                                                   child: Text("موافق"),
//                                                 ),
//                                               ],
//                                             );
//                                           },
//                                         );
//                                         return; //
//                                       }
//                                       setState(() {
//                                         GlobalVariables.hdrReturn[0].docTotal =
//                                             double.parse(controlerTotal.text);
//                                         GlobalVariables.hdrReturn[0].discP =
//                                             double.parse(controlerDisc.text);
//                                         GlobalVariables.hdrReturn[0].monyCash =
//                                             double.parse(controlerPaid.text);
//                                         GlobalVariables.hdrReturn[0].note =
//                                             controlerHdrNote.text;
//                                         calc();
//                                       });
//
//                                       var checker_Connection_Mode =
//                                       CacheHelper.getData(key: "ConnectionMode");
//
//                                       bool result = await InternetConnectionChecker
//                                           .instance
//                                           .hasConnection;
//                                       if (result == true &&
//                                           checker_Connection_Mode == true) {
//                                         print(
//                                             "checker_Connection_Mode_Value=====$checker_Connection_Mode");
//                                         print("Value Of Result = $result");
//                                         print("========DeforeDone-====");
//
//                                         try {
//                                           var response;
//                                           if (GlobalVariables.hdrReturn[0].serialID ==
//                                               0) {
//                                             print('salesInsert');
//                                             response = await Api.salesInsert(
//                                                 GlobalVariables.hdrReturn,
//                                                 GlobalVariables.dtlReturn);
//                                           } else {
//                                             print('salesUpdate');
//
//                                             response = await Api.salesUpdate(
//                                                 GlobalVariables.hdrReturn,
//                                                 GlobalVariables.dtlReturn);
//                                           }
//                                           if (response[0]["Result"] == "O.K") {
//                                             await SQLiteDbProvider.db
//                                                 .returnupdateListProducts(
//                                                 GlobalVariables.dtlReturn);
//
//                                             List<PosTblDealersModel> dealerNum;
//                                             if (GlobalVariables.hdrReturn[0].dealerId ==
//                                                 0) {
//                                               dealerNum = await SQLiteDbProvider.db
//                                                   .getDealerByIDSqlite(
//                                                   GlobalVariables
//                                                       .hdrReturn[0].dealerIDSqlite
//                                                       .toString());
//                                             } else {
//                                               dealerNum = await SQLiteDbProvider.db
//                                                   .getDealerById(GlobalVariables
//                                                   .hdrReturn[0].dealerId
//                                                   .toString());
//                                             }
//                                             setState(() async {
//                                               Navigator.pop(context);
//                                               showDialog(
//                                                 context: context,
//                                                 builder: (BuildContext context) =>
//                                                     saveInvoiceDialog(
//                                                         Type: 1,
//                                                         context: context,
//                                                         printEvent: () async {
//                                                           Navigator.push(context,
//                                                               MaterialPageRoute(
//                                                                   builder: (
//                                                                       context) {
//                                                                     return BluetoothScreen3333();
//                                                                   }));
//                                                           //       AppNavigator.navigateTo(context, BluetoothScreen3());
//                                                           //   await generatePdfAndprint(
//                                                           //   DataOfDtl:
//                                                           //       GlobalVariables.dtlReturnReturn,
//                                                           //   DataOfHdr:
//                                                           //       GlobalVariables.hdrReturn,
//                                                           // );
//
//                                                           // var userID = GlobalVariables
//                                                           //     .hdr[0].userCreate;
//                                                           // var agent = GlobalVariables
//                                                           //     .hdr[0].agentId;
//                                                           // var x = await SQLiteDbProvider
//                                                           //     .db
//                                                           //     .getMaxCode(2);
//                                                           // GlobalVariables.hdrReturn.clear();
//                                                           // GlobalVariables.dtlReturnReturn.clear();
//                                                           // PosTblSalesModel hdr1 =
//                                                           //     PosTblSalesModel(
//                                                           //         serialIdSqlite: x,
//                                                           //         agentId: agent,
//                                                           //         payKind: 1,
//                                                           //         userCreate: userID,
//                                                           //         createDate:
//                                                           //             DateTime.now()
//                                                           //                 .toString(),
//                                                           //         printCount: 0,
//                                                           //         serialID: 0,
//                                                           //         docDate:
//                                                           //             DateTime.now()
//                                                           //                 .toString(),
//                                                           //         docCase: 0,
//                                                           //         docOn: 0,
//                                                           //         docOnID: 0,
//                                                           //         refNo: x.toString());
//                                                           // GlobalVariables.hdrReturn.add(hdr1);
//                                                           // Navigator.pop(context);
//                                                         },
//                                                         whatsEvent: () async {
//                                                           File file =
//                                                           await generatePdfAndsendtowhatsapp(
//                                                             DataOfDtl:
//                                                             GlobalVariables.dtlReturn,
//                                                             DataOfHdr:
//                                                             GlobalVariables.hdrReturn,
//                                                           );
//                                                           await WhatsappShare
//                                                               .isInstalled(
//                                                               package: Package
//                                                                   .whatsapp)
//                                                               .then((val) async {
//                                                             await WhatsappShare
//                                                                 .shareFile(
//                                                               phone:
//                                                               '2${dealerNum[0]
//                                                                   .mobile}',
//                                                               filePath: [
//                                                                 (file.path)
//                                                               ],
//                                                             ).catchError((
//                                                                 error) {});
//                                                           });
//                                                           var userID = GlobalVariables
//                                                               .hdrReturn[0].userCreate;
//                                                           var agent = GlobalVariables
//                                                               .hdrReturn[0].agentId;
//                                                           var x = await SQLiteDbProvider
//                                                               .db
//                                                               .getMaxCode(4);
//                                                           GlobalVariables.hdrReturn
//                                                               .clear();
//                                                           GlobalVariables.dtlReturn
//                                                               .clear();
//                                                           PosTblSalesModel hdr1 =
//                                                           PosTblSalesModel(
//                                                               serialIdSqlite: x,
//                                                               agentId: agent,
//                                                               payKind: 1,
//                                                               docType: 4,
//                                                               userCreate: userID,
//                                                               createDate:
//                                                               DateTime.now()
//                                                                   .toString(),
//                                                               printCount: 0,
//                                                               serialID: 0,
//                                                               docDate:
//                                                               DateTime.now()
//                                                                   .toString(),
//                                                               docCase: 0,
//                                                               docOn: 0,
//                                                               docOnID: 0,
//                                                               refNo: x.toString());
//                                                           GlobalVariables.hdrReturn.add(
//                                                               hdr1);
//                                                           Navigator.pop(context);
//                                                         },
//                                                         finishEvent: () async {
//                                                           var userID = GlobalVariables
//                                                               .hdrReturn[0].userCreate;
//                                                           var agent = GlobalVariables
//                                                               .hdrReturn[0].agentId;
//                                                           var x = await SQLiteDbProvider
//                                                               .db
//                                                               .getMaxCode(4);
//                                                           GlobalVariables.hdrReturn
//                                                               .clear();
//                                                           GlobalVariables.dtlReturn
//                                                               .clear();
//                                                           PosTblSalesModel hdr1 =
//                                                           PosTblSalesModel(
//                                                               serialIdSqlite: x,
//                                                               agentId: agent,
//                                                               payKind: 1,
//                                                               docType: 4,
//                                                               userCreate: userID,
//                                                               createDate:
//                                                               DateTime.now()
//                                                                   .toString(),
//                                                               printCount: 0,
//                                                               serialID: 0,
//                                                               docDate:
//                                                               DateTime.now()
//                                                                   .toString(),
//                                                               docCase: 0,
//                                                               docOn: 0,
//                                                               docOnID: 0,
//                                                               refNo: x.toString());
//                                                           GlobalVariables.hdrReturn.add(
//                                                               hdr1);
//                                                           Navigator.pop(context);
//                                                         },
//                                                         invoiceNum: GlobalVariables
//                                                             .hdrReturn[0].serialIdSqlite
//                                                             .toString()),
//                                               );
//                                               if (_payKind == PayKind.cash) {
//                                                 await SQLiteDbProvider.db
//                                                     .returnCashInvoice(GlobalVariables
//                                                     .hdrReturn[0].docNetPrice);
//                                               } else if (_payKind == PayKind.agel) {
//                                                 //     await SQLiteDbProvider.db.addCashInvoice(
//                                                 //      GlobalVariables.hdrReturn[0].monyCash);
//                                                 GlobalVariables.hdrReturn[0].monyCash = 0;
//
//                                                 await SQLiteDbProvider.db
//                                                     .returnBalanceToDealerBalanceById(
//                                                     GlobalVariables
//                                                         .hdrReturn[0].dealerId!,
//                                                     (GlobalVariables
//                                                         .hdrReturn[0].docNetPrice));
//                                               } else {
//                                                 return null;
//                                               }
//
//                                               calc();
//                                             });
//                                           }
//                                         } catch (e) {
//                                           print(e);
//                                         }
//
//                                         // if (response == 200) {
//                                         //  GlobalVariables.hdrReturn[0].serialIdSqlite
//                                         //   GlobalVariables.hdrReturn[0].dealerId
//                                         //  'CREATE TABLE Pos_TblDealers (DealerID INTEGER,StoreId INTEGER,DealerCode TEXT,DealerName TEXT,GlRefID INTEGER,GlRefCode TEXT,DealerCat TEXT,SalPriceID INTEGER,PriceListID INTEGER,AllowCredit INTEGER,CreditLimit NUMERIC,AgentID INTEGER,RegionID INTEGER,Mobile Text,Address Text,Segel Text,TaxCard Text,DealerIDSqlite INTEGER)',
//
//                                         //   GlobalVariables.hdrReturn[0].docTotal =
//                                         //       double.parse(controlerTotal.text);
//                                         //   GlobalVariables.hdrReturn[0].discP =
//                                         //       double.parse(controlerDisc.text);
//                                         //   GlobalVariables.hdrReturn[0].monyCash =
//                                         //       double.parse(controlerPaid.text);
//                                         //   GlobalVariables.hdrReturn[0].note = controlerHdrNote.text;
//                                         //   calc();
//
//                                         // ScaffoldMessenger.of(context).showSnackBar(snackBar);
//                                         //  }
//                                       }
//                                       else {
//                                         int? result = await SQLiteDbProvider.db
//                                             .saveSalesInv(
//                                             hdr: GlobalVariables.hdrReturn[0],
//                                             dtl: GlobalVariables.dtlReturn);
//                                         await SQLiteDbProvider.db
//                                             .returnupdateListProducts(
//                                             GlobalVariables.dtlReturn);
//
//                                         List<PosTblDealersModel> dealerNum;
//                                         if (GlobalVariables.hdrReturn[0].dealerId == 0) {
//                                           dealerNum = await SQLiteDbProvider.db
//                                               .getDealerByIDSqlite(GlobalVariables
//                                               .hdrReturn[0].dealerIDSqlite
//                                               .toString());
//                                         } else {
//                                           dealerNum = await SQLiteDbProvider.db
//                                               .getDealerById(GlobalVariables
//                                               .hdrReturn[0].dealerId
//                                               .toString());
//                                         }
//                                         //   dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrReturn[0].dealerId.toString());
//                                         //   if(dealerNum[0] !=0){
//
//                                         // dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrReturn[0].dealerId.toString());
//                                         //  print(dealerNum[0].mobile);
//
//                                         // } else if (dealerNum == 0){
//
//                                         // dealerNum= await SQLiteDbProvider.db.getDealerSqliteDealerid (GlobalVariables.hdrReturn[0].dealerIDSqlite.toString());
//                                         // print(dealerNum[0].mobile);
//
//                                         // }
//                                         print(" Result ============== ${result}");
//                                         //  if ( result == 1) {
//                                         Navigator.pop(context);
//                                         showDialog(
//                                           context: context,
//                                           builder: (BuildContext context) =>
//                                               saveInvoiceDialog(
//                                                   Type: 1,
//                                                   context: context,
//                                                   printEvent: () async {
//                                                     //  final pdf =  await generatePdfAndPrinting(
//                                                     //    DataOfDtl: GlobalVariables.dtlReturnReturn,
//                                                     //       DataOfHdr: GlobalVariables.hdrReturn,
//                                                     //       );
//                                                     Navigator.push(context,
//                                                         MaterialPageRoute(
//                                                             builder: (context) {
//                                                               return BluetoothScreen3333();
//                                                             }));
//
//                                                     //  AppNavigator.navigateTo(context, PrintPage());
//                                                     //  AppNavigator.navigateTo(context, BluetoothScreen3());
//
//                                                     // var userID = GlobalVariables
//                                                     //     .hdr[0].userCreate;
//                                                     // var agent =
//                                                     //     GlobalVariables.hdrReturn[0].agentId;
//                                                     // var x = await SQLiteDbProvider.db
//                                                     //     .getMaxCode(2);
//                                                     // GlobalVariables.hdrReturn.clear();
//                                                     // GlobalVariables.dtlReturnReturn.clear();
//                                                     // PosTblSalesModel hdr1 =
//                                                     //     PosTblSalesModel(
//                                                     //         serialIdSqlite: x,
//                                                     //         agentId: agent,
//                                                     //         payKind: 1,
//                                                     //         userCreate: userID,
//                                                     //         createDate: DateTime.now()
//                                                     //             .toString(),
//                                                     //         printCount: 0,
//                                                     //         serialID: 0,
//                                                     //         docDate: DateTime.now()
//                                                     //             .toString(),
//                                                     //         docCase: 0,
//                                                     //         docOn: 0,
//                                                     //         docOnID: 0,
//                                                     //         refNo: x.toString());
//                                                     // GlobalVariables.hdrReturn.add(hdr1);
//                                                     // Navigator.pop(context);
//                                                   },
//                                                   whatsEvent: () async {
//                                                     File file =
//                                                     await generatePdfAndsendtowhatsapp(
//                                                       DataOfDtl: GlobalVariables
//                                                           .dtlReturn,
//                                                       DataOfHdr: GlobalVariables
//                                                           .hdrReturn,
//                                                     );
//                                                     print(" File Name : ${file
//                                                         .path}");
//                                                     //    print(dealerNum[0].mobile);
//                                                     await WhatsappShare.isInstalled(
//                                                         package: Package.whatsapp)
//                                                         .then((val) async {
//                                                       await WhatsappShare.shareFile(
//                                                         phone:
//                                                         '2${dealerNum[0].mobile}',
//                                                         //  phone: '201200082076',
//                                                         filePath: ["${file.path}"],
//                                                       ).catchError((error) {
//                                                         print(error.toString());
//                                                       });
//                                                     });
//                                                     var userID = GlobalVariables
//                                                         .hdrReturn[0].userCreate;
//                                                     var agent =
//                                                         GlobalVariables.hdrReturn[0]
//                                                             .agentId;
//                                                     var x = await SQLiteDbProvider
//                                                         .db
//                                                         .getMaxCode(4);
//                                                     GlobalVariables.hdrReturn.clear();
//                                                     GlobalVariables.dtlReturn.clear();
//                                                     PosTblSalesModel hdr1 =
//                                                     PosTblSalesModel(
//                                                         serialIdSqlite: x,
//                                                         agentId: agent,
//                                                         payKind: 1,
//                                                         docType: 4,
//                                                         userCreate: userID,
//                                                         createDate: DateTime.now()
//                                                             .toString(),
//                                                         printCount: 0,
//                                                         serialID: 0,
//                                                         docDate: DateTime.now()
//                                                             .toString(),
//                                                         docCase: 0,
//                                                         docOn: 0,
//                                                         docOnID: 0,
//                                                         refNo: x.toString());
//                                                     GlobalVariables.hdrReturn.add(hdr1);
//                                                     Navigator.pop(context);
//                                                   },
//                                                   finishEvent: () async {
//                                                     var userID = GlobalVariables
//                                                         .hdrReturn[0].userCreate;
//                                                     var agent =
//                                                         GlobalVariables.hdrReturn[0]
//                                                             .agentId;
//                                                     var x = await SQLiteDbProvider
//                                                         .db
//                                                         .getMaxCode(4);
//                                                     GlobalVariables.hdrReturn.clear();
//                                                     GlobalVariables.dtlReturn.clear();
//                                                     PosTblSalesModel hdr1 =
//                                                     PosTblSalesModel(
//                                                         serialIdSqlite: x,
//                                                         agentId: agent,
//                                                         payKind: 1,
//                                                         docType: 4,
//                                                         userCreate: userID,
//                                                         createDate: DateTime.now()
//                                                             .toString(),
//                                                         printCount: 0,
//                                                         serialID: 0,
//                                                         docDate: DateTime.now()
//                                                             .toString(),
//                                                         docCase: 0,
//                                                         docOn: 0,
//                                                         docOnID: 0,
//                                                         refNo: x.toString());
//                                                     GlobalVariables.hdrReturn.add(hdr1);
//                                                     Navigator.pop(context);
//                                                   },
//                                                   invoiceNum: GlobalVariables
//                                                       .hdrReturn[0].serialIdSqlite
//                                                       .toString()),
//                                         );
//                                         if (_payKind == PayKind.cash) {
//                                           await SQLiteDbProvider.db.returnCashInvoice(
//                                               GlobalVariables.hdrReturn[0].docNetPrice);
//                                         } else if (_payKind == PayKind.agel) {
//                                           // await SQLiteDbProvider.db.addCashInvoice(
//                                           //   GlobalVariables.hdrReturn[0].monyCash);
//                                           GlobalVariables.hdrReturn[0].monyCash = 0;
//
//                                           await SQLiteDbProvider.db
//                                               .returnBalanceToDealerBalanceById(
//                                               GlobalVariables.hdrReturn[0].dealerId!,
//                                               (GlobalVariables.hdrReturn[0].docNetPrice));
//                                         } else if (_payKind == PayKind.visa) {}
//
//                                         calc();
//                                         //   }
//                                         // }else {
//                                         //   print("Wrong happen");
//
//                                         // }
//                                       }
//                                       //  } else  if (GlobalVariables.dtlReturn.isEmpty && GlobalVariables.hdrReturn.isEmpty){
//                                       //               AwesomeDialog(
//                                       //                     context: context,
//                                       //                     dialogType: DialogType.error,
//                                       //                     headerAnimationLoop: false,
//                                       //                     animType: AnimType.bottomSlide,
//                                       //                     title: 'تنبيه',
//                                       //                     desc: "برجاء اختيار الاصناف و العميل ",
//                                       //                     buttonsTextStyle: const TextStyle(
//                                       //                         color: Colors.black),
//                                       //                     showCloseIcon: true,
//                                       //                     btnOkOnPress: () {
//                                       //                       Navigator.pop(context);
//                                       //                     },
//                                       //                   ).show();
//
//                                       //  } else if (GlobalVariables.dtlReturn.isEmpty ) {
//                                       //       AwesomeDialog(
//                                       //                     context: context,
//                                       //                     dialogType: DialogType.error,
//                                       //                     headerAnimationLoop: false,
//                                       //                     animType: AnimType.bottomSlide,
//                                       //                     title: 'تنبيه',
//                                       //                     desc: ' برجاء اختيار الاصناف ',
//                                       //                     buttonsTextStyle: const TextStyle(
//                                       //                         color: Colors.black),
//                                       //                     showCloseIcon: true,
//                                       //                     btnOkOnPress: () {
//                                       //                       Navigator.pop(context);
//                                       //                     },
//                                       //                   ).show();
//
//                                       //  } else if (GlobalVariables.hdrReturn[0].dealerId == null ){
//                                       //    AwesomeDialog(
//                                       //                     context: context,
//                                       //                     dialogType: DialogType.error,
//                                       //                     headerAnimationLoop: false,
//                                       //                     animType: AnimType.bottomSlide,
//                                       //                     title: 'تنبيه',
//                                       //                     desc: 'برجاء اختيار العميل اولاً',
//                                       //                     buttonsTextStyle: const TextStyle(
//                                       //                         color: Colors.black),
//                                       //                     showCloseIcon: true,
//                                       //                     btnOkOnPress: () {
//                                       //                       Navigator.pop(context);
//                                       //                     },
//                                       //                   ).show();
//                                     }
//                                   },
//                                   child: const Text('حفظ', style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 14,
//                                       fontFamily: "alex",
//                                       fontWeight: FontWeight.w400),),
//                                 ),
//                               ],
//                             )));
//           }, icon: Icon(Icons.money,color: Colors.white,size: 23,))
//         ],
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
//           onPressed: () {
//             Navigator.of(context).pop();
//           },
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 8),
//         child: Column(
//           children: [
//             SizedBox(height: 15,),
//
//             SizedBox(height: 25,),
//
//
//             SizedBox(height: 12,),
//
//
//             SizedBox(height: 20),
//             Table(
//               children: [
//                 // TableRow الأول
//                 TableRow(
//                   decoration: const BoxDecoration(
//                     color: Color(0xff5D8AA8),
//                     border: Border.symmetric(horizontal: BorderSide(color: Color(0xff5D8AA8), width: 0.5)),
//                   ),
//                   children: [
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Row(
//                         children: [
//                           Container(
//                             width: MediaQuery.of(context).size.width * 0.25,
//                             padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                             child: const Text(
//                               'الاجمالي',
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 color: Colors.white,
//                                 fontFamily: "alex",
//                                 fontWeight: FontWeight.w500,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                           Container(
//                             width: MediaQuery.of(context).size.width * 0.25,
//                             padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                             child: const Text(
//                               'الكمية',
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 color: Colors.white,
//                                 fontFamily: "alex",
//                                 fontWeight: FontWeight.w500,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                           Container(
//                             width: MediaQuery.of(context).size.width * 0.25,
//                             padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                             child: const Text(
//                               'السعر',
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 color: Colors.white,
//                                 fontFamily: "alex",
//                                 fontWeight: FontWeight.w500,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                           Container(
//                             width: MediaQuery.of(context).size.width * 0.25,
//                             padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                             child: const Text(
//                               'المنتج',
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 color: Colors.white,
//                                 fontFamily: "alex",
//                                 fontWeight: FontWeight.w500,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 // TableRow الثاني
//                 TableRow(
//                   decoration: const BoxDecoration(
//                     border: Border.symmetric(horizontal: BorderSide(color: Color(0xff5D8AA8), width: 0.5)),
//                   ),
//                   children: [
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Column(
//                         children: filteredSalesList.isNotEmpty
//                             ? filteredSalesList.map((sale) {
//                           return InkWell(
//                              onTap: () async{
//                                StatefulBuilder(
//                                  builder: (context, StateSetter setState) =>
//                                      AlertDialog(
//                                        shape: RoundedRectangleBorder(
//                                            borderRadius: BorderRadius.circular(0)
//                                        ),
//                                        title: Text(
//                                          '${sale['ItemNameArabic']}',
//                                          style: TextStyle(fontSize: 15, fontFamily: "alex"),
//                                          textAlign: TextAlign.center,),
//                                        content: SingleChildScrollView(
//                                          child: Column(
//                                            mainAxisSize: MainAxisSize.min,
//                                            crossAxisAlignment: CrossAxisAlignment.start,
//                                            children: <Widget>[
//                                              SizedBox(height: 20,),
//                                              const Text(
//                                                "خطة التسعير",
//                                                style: TextStyle(fontSize: 13.5, fontFamily: "alex"),
//                                              ),
//                                              SizedBox(height: 5,),
//
//
//                                              const SizedBox(
//                                                height: 10,
//                                              ),
//                                              Container(
//                                                child: SingleChildScrollView(
//                                                  child: Column(
//                                                    crossAxisAlignment: CrossAxisAlignment.start,
//                                                    children: [
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      const Text(
//                                                        "الوحدة",
//                                                        style: TextStyle(
//                                                            fontSize: 13, fontFamily: "alex"),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      Container(
//                                                          height: 42,
//                                                          width: double.infinity,
//                                                          padding: const EdgeInsets.symmetric(
//                                                              vertical: 10, horizontal: 5),
//                                                          decoration: BoxDecoration(
//                                                            border: Border.all(
//                                                                color: Colors.black54, width: 0.5),
//                                                            borderRadius: const BorderRadius.all(
//                                                                Radius.circular(
//                                                                    5.0) //                 <--- border radius here
//                                                            ),
//                                                          ),
//                                                          child: Text(
//
//                                                            '${sale['ItemNameArabic']}',
//                                                            style: TextStyle(
//                                                                fontFamily: "alex", fontSize: 13),)),
//                                                    ],
//                                                  ),
//                                                ),
//                                              ),
//                                              const SizedBox(
//                                                height: 20.0,
//                                              ),
//                                              Container(
//                                                child: SingleChildScrollView(
//                                                  child: Column(
//                                                    crossAxisAlignment: CrossAxisAlignment.start,
//
//                                                    children: [
//                                                      const Text(
//                                                        "سعر البيع",
//                                                        style: TextStyle(
//                                                            fontSize: 13, fontFamily: "alex"),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      TextField(
//                                                          controller: controlerItemPrice,
//
//                                                          showCursor: false,
//                                                          keyboardType: TextInputType.number,
//                                                          style: TextStyle(
//                                                              fontFamily: "alex", fontSize: 14),
//                                                          onTap: () =>
//                                                          controlerItemPrice.selection =
//                                                              TextSelection(
//                                                                  baseOffset: 0,
//                                                                  extentOffset:
//                                                                  controlerItemPrice.value.text.length),
//                                                          onChanged: (text) {
//                                                            setState(() {
//                                                              GlobalVariables.dtlReturn[index].itemPrice =
//                                                                  double.parse(text);
//                                                              ischange = false;
//                                                            });
//                                                          },
//                                                          decoration: InputDecoration(
//                                                              isCollapsed: true,
//                                                              contentPadding: EdgeInsets.symmetric(
//                                                                  vertical: 10, horizontal: 5),
//                                                              enabledBorder: OutlineInputBorder(
//                                                                  borderSide: BorderSide(
//                                                                      color: Colors.black54, width: 0.5)
//                                                              ),
//                                                              focusedBorder: OutlineInputBorder(
//                                                                  borderSide: BorderSide(
//                                                                      color: Colors.black54, width: 0.5)
//                                                              ))
//                                                      ),
//                                                    ],
//                                                  ),
//                                                ),
//                                              ),
//                                              const SizedBox(
//                                                height: 20.0,
//                                              ),
//                                              Container(
//                                                child: SingleChildScrollView(
//                                                  child: Column(
//                                                    crossAxisAlignment: CrossAxisAlignment.start,
//                                                    children: [
//                                                      const Text(
//                                                        "الكمية",
//                                                        style: TextStyle(
//                                                            fontSize: 13, fontFamily: "alex"),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      Container(
//                                                        child: Focus(
//                                                          child: TextField(
//                                                              controller: controlerQuantity,
//                                                              textDirection: TextDirection.rtl,
//                                                              showCursor: false,
//                                                              keyboardType: TextInputType.number,
//                                                              onTap: () =>
//                                                              controlerQuantity.selection =
//                                                                  TextSelection(
//                                                                      baseOffset: 0,
//                                                                      extentOffset:
//                                                                      controlerQuantity.value.text.length),
//                                                              onChanged: (text) {
//                                                                setState(() {
//                                                                  GlobalVariables.dtlReturn[index].quantity =
//                                                                      double.parse(text);
//                                                                });
//                                                              },
//                                                              style: const TextStyle(
//                                                                  fontSize: 13, fontFamily: "alex"),
//                                                              decoration: const InputDecoration(
//                                                                  isCollapsed: true,
//                                                                  contentPadding: EdgeInsets.symmetric(
//                                                                      vertical: 10, horizontal: 5),
//                                                                  enabledBorder: OutlineInputBorder(
//                                                                      borderSide: BorderSide(
//                                                                          color: Colors.black54, width: 0.5)
//                                                                  ),
//                                                                  focusedBorder: OutlineInputBorder(
//                                                                      borderSide: BorderSide(
//                                                                          color: Colors.black54, width: 0.5)
//                                                                  ))
//                                                          ),
//                                                          onFocusChange: (hasFocus) {
//                                                            if (hasFocus == false) {
//                                                              FocusScope.of(context).unfocus();
//                                                            }
//                                                            ;
//                                                          },
//                                                        ),
//                                                      ),
//                                                      const SizedBox(
//                                                        height: 20.0,
//                                                      ),
//                                                      const Text(
//
//                                                        "اجمالي السعر",
//                                                        style: TextStyle(
//                                                            fontFamily: 'alex', fontSize: 13),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      Container(
//                                                          height: 41,
//                                                          width: double.infinity,
//                                                          padding: const EdgeInsets.symmetric(
//                                                              vertical: 10, horizontal: 5),
//                                                          decoration: BoxDecoration(
//                                                            border: Border.all(
//                                                                color: Colors.black54, width: 0.5),
//                                                            borderRadius: const BorderRadius.all(
//                                                                Radius.circular(
//                                                                    5.0) //                 <--- border radius here
//                                                            ),
//                                                          ),
//                                                          child: Text(
//                                                              style: TextStyle(
//                                                                  fontSize: 14, fontFamily: "alex"),
//
//                                                              (double.parse(controlerQuantity.text) *
//                                                                  double.parse(controlerItemPrice.text))
//                                                                  .toString())),
//                                                    ],
//                                                  ),
//                                                ),
//                                              ),
//                                              const SizedBox(
//                                                height: 20.0,
//                                              ),
//                                              Container(
//                                                child: SingleChildScrollView(
//                                                  child: Column(
//                                                    crossAxisAlignment: CrossAxisAlignment.start,
//
//                                                    children: [
//                                                      const Text(
//                                                        "خصم قيمة",
//                                                        style: TextStyle(
//                                                            fontFamily: "alex", fontSize: 13),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      Focus(
//                                                        child: TextField(
//                                                            style: const TextStyle(
//                                                                fontSize: 14.0,
//                                                                fontFamily: "alex"
//                                                            ),
//                                                            controller: controlerDiscVal,
//
//                                                            showCursor: false,
//                                                            keyboardType: TextInputType.number,
//                                                            onTap: () =>
//                                                            controlerDiscVal.selection =
//                                                                TextSelection(
//                                                                    baseOffset: 0,
//                                                                    extentOffset:
//                                                                    controlerDiscVal.value.text.length),
//                                                            onChanged: (text) {
//                                                              setState(() {
//                                                                GlobalVariables.dtlReturn[index].discvDtl =
//                                                                    double.parse(text);
//                                                              });
//                                                            },
//                                                            decoration: const InputDecoration(
//                                                                isCollapsed: true,
//                                                                contentPadding: EdgeInsets.symmetric(
//                                                                    vertical: 10, horizontal: 5),
//                                                                enabledBorder: OutlineInputBorder(
//                                                                    borderSide: BorderSide(
//                                                                        color: Colors.black54, width: 0.5)
//                                                                ),
//                                                                focusedBorder: OutlineInputBorder(
//                                                                    borderSide: BorderSide(
//                                                                        color: Colors.black54, width: 0.5)
//                                                                ))
//                                                        ),
//                                                        onFocusChange: (hasFocus) {
//                                                          if (hasFocus == false) {
//                                                            FocusScope.of(context).unfocus();
//                                                          }
//                                                          ;
//                                                        },
//                                                      ),
//                                                      const SizedBox(
//                                                        height: 20.0,
//                                                      ),
//                                                      const Text(
//                                                        "خصم نسبة",
//                                                        style: TextStyle(
//                                                            fontFamily: "alex", fontSize: 13),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      TextField(
//                                                          style: const TextStyle(
//                                                              fontSize: 14.0,
//                                                              fontFamily: "alex"
//                                                          ),
//                                                          controller: controlerDiscPer,
//                                                          showCursor: false,
//                                                          keyboardType: TextInputType.number,
//                                                          onTap: () =>
//                                                          controlerDiscPer.selection = TextSelection(
//                                                              baseOffset: 0,
//                                                              extentOffset: controlerDiscPer.value.text
//                                                                  .length),
//                                                          onChanged: (text) {
//                                                            setState(() {
//                                                              GlobalVariables.dtlReturn[index].discPDtl =
//                                                                  double.parse(text);
//                                                            });
//                                                          },
//                                                          decoration: const InputDecoration(
//                                                              isCollapsed: true,
//                                                              contentPadding: EdgeInsets.symmetric(
//                                                                  vertical: 10, horizontal: 5),
//                                                              enabledBorder: OutlineInputBorder(
//                                                                  borderSide: BorderSide(
//                                                                      color: Colors.black54, width: 0.5)
//                                                              ),
//                                                              focusedBorder: OutlineInputBorder(
//                                                                  borderSide: BorderSide(
//                                                                      color: Colors.black54, width: 0.5)
//                                                              ))
//                                                      ),
//                                                      const SizedBox(
//                                                        height: 20.0,
//                                                      ),
//                                                    ],
//                                                  ),
//                                                ),
//                                              ),
//
//                                              Container(
//                                                child: SingleChildScrollView(
//                                                  child: Column(
//
//                                                    crossAxisAlignment: CrossAxisAlignment.start,
//                                                    children: [
//                                                      const Text(
//                                                        "ملاحظات",
//                                                        style: TextStyle(
//                                                            fontSize: 13, fontFamily: "alex"),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      TextField(
//                                                        controller: controlerNote,
//
//                                                        style: TextStyle(fontSize: 13, fontFamily: "alex"),
//                                                        decoration:
//                                                        const InputDecoration(
//                                                            isCollapsed: true,
//                                                            contentPadding: EdgeInsets.symmetric(
//                                                                vertical: 10, horizontal: 5),
//                                                            enabledBorder: OutlineInputBorder(
//                                                                borderSide: BorderSide(
//                                                                    color: Colors.black54, width: 0.5)
//                                                            ),
//                                                            focusedBorder: OutlineInputBorder(
//                                                                borderSide: BorderSide(
//                                                                    color: Colors.black54, width: 0.5)
//                                                            )),
//                                                      ),
//                                                    ],
//                                                  ),
//                                                ),
//                                              ),
//                                              const SizedBox(
//                                                height: 20.0,
//                                              ),
//                                              SizedBox(
//                                                child: SingleChildScrollView(
//                                                  child: Column(
//
//                                                    crossAxisAlignment: CrossAxisAlignment.start,
//                                                    children: [
//                                                      const Text(
//                                                        "رصيد الصنف",
//                                                        style: TextStyle(
//                                                            fontFamily: "alex", fontSize: 13),),
//                                                      const SizedBox(
//                                                        height: 12.0,
//                                                      ),
//                                                      Container(
//                                                          height: 41,
//                                                          width: double.infinity,
//                                                          padding: const EdgeInsets.symmetric(
//                                                              vertical: 10, horizontal: 5),
//                                                          decoration: BoxDecoration(
//                                                            border: Border.all(
//                                                                color: Colors.black54, width: 0.5),
//                                                            borderRadius: const BorderRadius.all(
//                                                                Radius.circular(
//                                                                    5.0) //                 <--- border radius here
//                                                            ),
//                                                          ),
//                                                          child: Text(
//
//                                                              style: TextStyle(
//                                                                  fontSize: 14, fontFamily: "alex"),
//                                                              //  CacheHelper.getData(key: "ConnectionMode") ? stockChange.toString() :
//                                                              GlobalVariables.dtlReturn[index].stockQuantity
//                                                                  .toString())),
//                                                    ],
//                                                  ),
//                                                ),
//                                              ),
//                                              const SizedBox(
//                                                height: 10.0,
//                                              ),
//                                            ],
//                                          ),
//                                        ),
//                                        actions: <Widget>[
//                                          ElevatedButton(
//                                            style: ElevatedButton.styleFrom(
//                                                backgroundColor: Color(0xffBF4F51),
//                                                shape: RoundedRectangleBorder(
//                                                    borderRadius: BorderRadius.circular(5))),
//                                            onPressed: () async {
//                                              try {
//                                                setState(() {
//                                                  GlobalVariables.dtlReturn.removeAt(index);
//                                                  calc();
//                                                });
//
//                                                Navigator.of(context).pop();
//                                              } catch (e) {
//                                                print(e.toString());
//                                              }
//                                            },
//                                            child: const Text('حذف من الفاتورة', style: TextStyle(
//                                                fontFamily: "alex", fontSize: 13.5, color: Colors.white),),
//                                          ),
//                                          ElevatedButton(
//                                            style: ElevatedButton.styleFrom(
//                                                backgroundColor: Color(0xff5D8AA8),
//                                                shape: RoundedRectangleBorder(
//                                                    borderRadius: BorderRadius.circular(5))),
//                                            onPressed: () async {
//                                              setState(() {
//                                                if (ischange == true) {
//                                                  GlobalVariables.dtlReturn[index].itemPrice = x[0].itemPrice1;
//                                                } else {
//                                                  GlobalVariables.dtlReturn[index].itemPrice =
//                                                      double.parse(controlerItemPrice.text);
//                                                }
//
//                                                GlobalVariables.dtlReturn[index].quantity =
//                                                    double.parse(controlerQuantity.text);
//                                                GlobalVariables.dtlReturn[index].totalPrice =
//                                                    double.parse(controlerTotalPrice.text);
//                                                GlobalVariables.dtlReturn[index].discvDtl =
//                                                    double.parse(controlerDiscVal.text);
//                                                GlobalVariables.dtlReturn[index].discPDtl =
//                                                    double.parse(controlerDiscPer.text);
//                                                GlobalVariables.dtlReturn[index].salesDtlNote =
//                                                    controlerNote.text;
//                                                if (_payKind == PayKind.cash) {
//                                                  setState(() {
//                                                    _payKind = PayKind.cash;
//                                                    GlobalVariables.hdrReturn[0].payKind = 1;
//                                                  });
//                                                } else if (_payKind == PayKind.agel) {
//                                                  setState(() {
//                                                    _payKind = PayKind.agel;
//                                                    GlobalVariables.hdrReturn[0].payKind = 2;
//                                                  });
//                                                } else {
//                                                  setState(() {
//                                                    _payKind = PayKind.visa;
//                                                    GlobalVariables.hdrReturn[0].payKind = 5;
//                                                  });
//                                                }
//
//                                                //  selectedPriceModel = pos_prices_data[0];
//
//                                                calc();
//                                              });
//
//                                              Navigator.of(context).pop();
//                                              // print("PayKindFromSql : - ${GlobalVariables.hdrReturn[0].payKind}");
//                                              print(GlobalVariables.hdrReturn[0].docNetPrice);
//                                              //  var a=  await SQLiteDbProvider.db.readTableData("SELECT * FROM BoxCash");
//                                              //  print(a);
//                                            },
//                                            child: const Text('متابعة', style: TextStyle(
//                                                fontSize: 13.5, fontFamily: "alex", color: Colors.white),),
//                                          ),
//                                        ],
//                                      ),
//                                );
//
//                                },
//
//
//                             child: Row(
//                               children: [
//                                 Container(
//                                   width: MediaQuery.of(context).size.width * 0.25,
//                                   padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                                   child: Text(
//                                     "${sale['NetPrice']}",
//                                     style: const TextStyle(
//                                       fontSize: 15,
//                                       color: Color.fromARGB(255, 83, 82, 82),
//                                       fontFamily: "alex",
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ),
//                                 Container(
//                                   width: MediaQuery.of(context).size.width * 0.25,
//                                   padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                                   child: Text(
//                                     "${sale['Quantity']}",
//                                     style: const TextStyle(
//                                       fontSize: 15,
//                                       color: Color.fromARGB(255, 83, 82, 82),
//                                       fontFamily: "alex",
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ),
//                                 Container(
//                                   width: MediaQuery.of(context).size.width * 0.25,
//                                   padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                                   child: Text(
//                                     "${sale['totalPrice']}",
//                                     style: const TextStyle(
//                                       fontSize: 15,
//                                       color: Color.fromARGB(255, 83, 82, 82),
//                                       fontFamily: "alex",
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ),
//                                 Container(
//                                   width: MediaQuery.of(context).size.width * 0.25,
//                                   padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
//                                   child: Text(
//                                     "${sale['ItemNameArabic']}",
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       color: Color.fromARGB(255, 83, 82, 82),
//                                       fontFamily: "alex",
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         }).toList()
//                             : [
//                           Center(
//                             child: Text("No sales found."),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//
//               ],
//             )
//
//             // Container(
//             //   child: filteredSalesList.isNotEmpty
//             //       ? ListView.builder(
//             //     itemCount: filteredSalesList.length,
//             //     itemBuilder: (context, index) {
//             //       var sale = filteredSalesList[index];
//             //       return Container(
//             //         margin: EdgeInsets.only(bottom: 10),
//             //         child: ListTile(
//             //           isThreeLine: true,
//             //           shape: RoundedRectangleBorder(
//             //               side: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
//             //           ),
//             //           contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 10),
//             //           title: Text("اسم الصنف: ${sale['ItemNameArabic']}", style: TextStyle(fontSize: 14,color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
//             //           subtitle: Container(padding: EdgeInsets.only(top: 12),child: Text("السعر: ${sale['NetPrice']}", style: TextStyle(fontSize: 14,color:  Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500))),
//             //           trailing: Column(
//             //             mainAxisSize: MainAxisSize.min,
//             //             children: [
//             //               Text("الكمية: ${sale['Quantity']}", style: TextStyle(fontSize: 14,color:  Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
//             //               SizedBox(height: 12,),
//             //               Text("الخصم: ${sale['TotDiscDtl']}", style: TextStyle(fontSize: 14,color:  Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
//             //
//             //
//             //             ],
//             //           ),
//             //           onTap: (){
//             //             print(sale['SerialID']);
//             //             // Navigator.of(context).push(MaterialPageRoute(builder: (context){
//             //             //   return InvoiceDetails(salee: sale['SerialID'],);
//             //             //
//             //             // }));
//             //           },
//             //         ),
//             //       );
//             //     },
//             //   )
//             //       : Center(
//             //     child: Text("No sales found."),
//             //   ),
//             // ),
//           ],
//         ),
//       ),
//
//     );
//   }
// }
