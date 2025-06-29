// import 'package:flutter/foundation.dart';
// ignore_for_file: body_might_complete_normally_catch_error, unused_local_variable, use_build_context_synchronously, file_names, non_constant_identifier_names, sized_box_for_whitespace, avoid_print, unnecessary_brace_in_string_interps, unnecessary_string_interpolations, empty_statements, unused_element, prefer_typing_uninitialized_variables, unnecessary_null_comparison

import 'dart:async';

// 'package:qrscan/qrscan.dart' as scanner;
import 'dart:io';

//import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

//import 'package:my_car_wash/screens/bluetooth_screen_3.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_prices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitem_units_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemprices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemstocks_model.dart';
import 'package:pediaPOS/Data/Models/dealersBalance_model.dart';
import 'package:pediaPOS/UI/Sales/return_invoice_bluetoth.dart';

// import 'package:path_provider/path_provider.dart';
// import 'package:pediaPOS/UI/Invoice_Design_Model/InvoiceDesign.dart';
// import 'package:pediaPOS/Data/components/navigator.dart';
// import 'package:pediaPOS/UI/Pdf/Pdf_api.dart';
// import 'package:pediaPOS/UI/Pdf/generate_Pdf_api.dart';
// import 'package:pediaPOS/UI/PrinterPage/Blu-Print-Page.dart';
//import 'package:pediaPOS/UI/PrinterPage/Blu-Print-Page.dart';
import 'package:pediaPOS/UI/homeNew.dart';
import 'package:pediaPOS/bluetooth_module/blue_tooth_scanner.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/myjob/item_design_begin.dart';

// import 'package:rflutter_alert/rflutter_alert.dart';
// import 'package:provider/provider.dart';
import 'package:tafqit/tafqit.dart';

// import 'package:url_launcher/url_launcher.dart';
import 'package:whatsapp_share/whatsapp_share.dart';

import '../../Data/API_Methods/sales_data.dart';
import '../../Data/Models/SQLiteModels/fill_search_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblbarcodedtl.dart';
import '../../Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../Data/Models/SQLiteModels/sc_tblitems_model.dart';
import '../../Data/Models/agent_model.dart';

// import '../../Data/Provider/user_provider.dart';
import '../../Globals/GlobalVariables.dart';
import '../../core/utils/shared_widgets/confirmation_dialog.dart';
import '../Pdf/New_GeneratePdf.dart';
import '../edit_sales/presentation/views/read_invoices_header_online.dart';

class ReturnInvoiceScreen extends StatefulWidget {
  const ReturnInvoiceScreen({
    super.key,
  });

  @override
  ReturnInvoiceScreenState createState() => ReturnInvoiceScreenState();
}

enum PayKind { cash, agel, visa }

class ReturnInvoiceScreenState extends State<ReturnInvoiceScreen> {
  @override
  void initState() {
    super.initState();
    init();
  }

  late List<PosPricesModel> prices_data;

  init() async {
    var userID = CacheHelper.getData(key: "User_ID");
    var agents = await SQLiteDbProvider.db.getAgent();
    print("++++++++++++++++++++++++++++++++++++");

    pos_prices_data = await SQLiteDbProvider.db.getPosPriceData();
    print(pos_prices_data);
    if (GlobalVariables.defaultPriceId == 0) {
      GlobalVariables.defaultPriceId = pos_prices_data[0].priceId;
    }


    void checkIfItemExists(int id,) {
      // Check if an item with the given ID exists in the list
      bool exists = GlobalVariables.dtlReturn.any((item) => item.itemId == id);

      if (exists) {
        // If the item exists, print 'h'
        print('h');
      } else {
        // Optionally, handle the case where the item does not exist
        print('Item not found');
      }
    }
    //  await SQLiteDbProvider.db.initializeBoxCash();
    print(pos_prices_data.toString());
    selectedPriceModel = pos_prices_data[0];
    getDropdownMenuItems();
    agent = agents[0];
    print(agent.toString());
    var x = await SQLiteDbProvider.db.getMaxCode(4);
    if (GlobalVariables.hdrReturn.isEmpty) {
      PosTblSalesModel hdr1 = PosTblSalesModel(
          serialIdSqlite: x,
          agentId: agent.agentlID,
          payKind: 1,
          docType: 4,
          userCreate: userID,
          createDate: DateTime.now().toString(),
          printCount: 0,
          serialID: 0,
          docDate: DateTime.now().toString(),
          docCase: 0,
          docOn: 0,
          docOnID: 0,
          refNo: x.toString());
      GlobalVariables.hdrReturn.add(hdr1);
      setState(() {
        _payKind = PayKind.cash;
      });
    }
    controlerDealerName.text = GlobalVariables.hdrReturn[0].dealerName;
  }

  late PosPricesModel? selectedPriceModel;
  SCTblItemUnitsModel? selectedUnitsModel;

  late int PriceSaleIdOfDealerSelected = 0;

  List<DropdownMenuEntry<PosPricesModel>> getDropdownMenuItems() {
    List<DropdownMenuEntry<PosPricesModel>> dataPriceList = [];
    for (PosPricesModel pospriceList in pos_prices_data) {
      dataPriceList.add(
        DropdownMenuEntry(
          label: '${pospriceList.priceDisc} ',
          value: pospriceList,
        ),
      );
    }
    return dataPriceList;
  }

  addItemOrIncrementQuantityManual(SCTblItemsModel itemCheck) {
    // Check if an item with the given ID exists in the list
    int index = GlobalVariables.dtlReturn.indexWhere((item) =>
    item.itemId == itemCheck.itemID);

    if (index != -1) {
      // If the item exists, increment its quantity
      setState(() {
        GlobalVariables.dtlReturn[index].quantity += 1;
        calc();
      });
    } else {
      // If the item does not exist, add it to the list with quantity 1
      addItemToGrid(itemCheck);
    }
  }

  addItemOrIncrementQuantitybarcode(SCTblItemsModel itemCheck) {
    // Check if an item with the given ID exists in the list
    int index = GlobalVariables.dtlReturn.indexWhere((item) =>
    item.itemId == itemCheck.itemID);

    if (index != -1) {
      // If the item exists, increment its quantity
      setState(() {
        GlobalVariables.dtlReturn[index].quantity += 1;
        calc();
      });
    } else {
      // If the item does not exist, add it to the list with quantity 1

      // addItemToGrid(
      //       item[0], item_1[0].unitId, item_1[0].codeDtl, item_1[0].barcode);
    }
  }

  late List<PosPricesModel> pos_prices_data;
  late List<SCTblItemUnitsModel> pos_Units_data;


  late List<DropdownMenuEntry<PosPricesModel>> dropdownLenth;
  PayKind? _payKind;
  bool? paykindchecker;
  late int selectedPayKind;
  var Api = SalesData();
  var formKey = GlobalKey<FormState>();
  var tafqit = Tafqit();
  late AgentModel agent;
  bool showDealerSearch = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // يمنع الخروج من الصفحة الحالية
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => HomeNewScreen()), // الصفحة المستهدفة
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Color(0xff415769),
          title:

          Text(
            GlobalVariables.hdrReturn.isEmpty ||
                (GlobalVariables.hdrReturn.isNotEmpty &&
                    GlobalVariables.hdrReturn[0].serialID == 0)
                ? "مرتجع مبيعات حر"
                : "مرتجع مبيعات رقم ${GlobalVariables.hdrReturn[0]
                .serialUser}",
            style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 21,
            ),
            onPressed: goBack,
          ),
          actions: [
            if (GlobalVariables.hdrReturn.isEmpty ||
                (GlobalVariables.hdrReturn.isNotEmpty &&
                    GlobalVariables.hdrReturn[0].serialID == 0))
              PopupMenuButton(
                icon: const Icon(Icons.close, color: Colors.white),
                itemBuilder: (context) {
                  return [
                    const PopupMenuItem<int>(
                      value: 0,
                      child: Text(
                        "الغاء الفاتورة",
                        style: TextStyle(fontFamily: "alex", fontSize: 14),
                      ),
                    ),
                  ];
                },
                onSelected: (value) async {
                  bool result = await InternetConnectionChecker.instance
                      .hasConnection;
                  if (result && value == 0) {
                    setState(() async {
                      var userID = GlobalVariables.hdrReturn[0].userCreate;
                      var agent = GlobalVariables.hdrReturn[0].agentId;
                      var x = await SQLiteDbProvider.db.getMaxCode(4);
                      GlobalVariables.hdrReturn.clear();
                      GlobalVariables.dtlReturn.clear();
                      if (GlobalVariables.hdrReturn.isEmpty) {
                        PosTblSalesModel hdr1 = PosTblSalesModel(
                          serialIdSqlite: x,
                          agentId: agent,
                          payKind: 1,
                          docType: 4,
                          userCreate: userID,
                          createDate: DateTime.now().toString(),
                          printCount: 0,
                          serialID: 0,
                          docDate: DateTime.now().toString(),
                          docCase: 0,
                          docOn: 0,
                          docOnID: 0,
                          refNo: x.toString(),
                        );
                        GlobalVariables.hdrReturn.add(hdr1);
                      }
                      controlerDealerName.text =
                          GlobalVariables.hdrReturn[0].dealerName;
                    });
                  }
                },
              ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          child: Icon(Icons.person_outline),
          onPressed: () {
            showDialog(
                context: context,
                builder: (context) {
                  return StatefulBuilder(
                      builder: (context, setState) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(0),
                          ),
                          title: SingleChildScrollView(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [

                                  Center(child: Text('بيانات العميل',
                                    style: TextStyle(fontSize: 18,
                                        fontWeight: FontWeight.w500),
                                    textAlign: TextAlign.center,)),
                                  SizedBox(height: 18,),
                                  Text("رصيد العميل: ${controlerDealerBalance
                                      .text} ", style: TextStyle(fontSize: 16,
                                      fontWeight: FontWeight.w500)),
                                  SizedBox(height: 14,),
                                  Text(
                                      "فئة العميل: ${controlerDealerCat.text} ",
                                      style: TextStyle(fontSize: 16,
                                          fontWeight: FontWeight.w500))
                                ]),
                          ),
                        );
                      }
                  );
                }
            );
          },
        ),
        body: Form(
            key: formKey,
            child: Column(
              textDirection: TextDirection.rtl,
              children: [
                SizedBox(height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    getGestureHdr(
                      const Icon(
                        Icons.attach_money,
                        size: 35,
                        color: Color(0xff415769),
                      ),
                    ),
                    Expanded(
                      child: TypeAheadField<SCTblItemsModel>(
                          hideOnEmpty: true,
                          hideOnSelect: true,
                          hideWithKeyboard: true,
                          controller: controlerItemName,
                          suggestionsCallback: (pattern) async {
                            if (pattern.length > 1) {
                              return await SQLiteDbProvider.db
                                  .getItemByName(pattern);
                            } else {
                              return [];
                            }
                          },
                          builder: (context, controller, focusNode) {
                            return TextFormField(
                                textDirection: TextDirection.rtl,
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                textAlign: TextAlign.right,
                                style: TextStyle(fontSize: 14),

                                decoration: const InputDecoration(

                                    enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Color(0xff415769),
                                            width: 0.5)

                                    ),
                                    focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Color(0xff415769),
                                            width: 0.5)

                                    ),
                                    isCollapsed: true,
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 12, horizontal: 10),

                                    hintText: 'اسم الصنف',
                                    hintStyle: TextStyle(
                                        fontSize: 14, color: Colors.black54)
                                ));
                          },
                          itemBuilder: (context, item) {
                            final x = item;
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(0),
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(0)),
                                title: Text(
                                  style: TextStyle(fontSize: 14,
                                      color: Colors.black87,
                                      fontFamily: "alex"),
                                  x.itemName,
                                  overflow: TextOverflow.ellipsis,

                                ),
                              ),
                            );
                          },
                          onSelected: (item) async {
                            //   addItemOrIncrementQuantityManual(item);
                            int index = GlobalVariables.dtlReturn.indexWhere((
                                product) => product.itemId == item.itemID);

                            if (index != -1) {
                              // If the item exists, increment its quantity
                              setState(() {
                                GlobalVariables.dtlReturn[index].quantity += 1;
                                calc();
                              });
                            } else {
                              // If the item does not exist, add it to the list with quantity 1
                              await addItemToGrid(item);
                            }
                            //     addItemToGrid(item);
                          }),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          showDealerSearch = !showDealerSearch;
                        });
                      },
                      icon: const Icon(
                        Icons.person_add_alt_1_outlined,
                        color: Color(0xff415769),
                        size: 35,
                      ),
                    ),
                    IconButton(
                      onPressed: openBarcode,
                      icon: Image.asset(
                        "assets/images/Barcode.png",
                        width: 35,
                        height: 35,
                      ),
                    )
                  ],
                ),
                SizedBox(height: 10,),

                Visibility(
                  visible: showDealerSearch,
                  child: Column(
                    children: [
                      const SizedBox(height: 7),
                      SizedBox(
                        height: 50,
                        child: TypeAheadField<PosTblDealersModel>(
                          hideOnEmpty: true,
                          hideOnSelect: true,
                          hideWithKeyboard: true,
                          hideOnUnfocus: true,
                          controller: controlerDealerName,
                          suggestionsCallback: (pattern) async {
                            if (pattern.length > 1) {
                              return await SQLiteDbProvider.db
                                  .getDealerByName(pattern);
                            } else {
                              return [];
                            }
                          },
                          builder: (context, controller, focusNode) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12),
                              child: TextFormField(
                                  textDirection: TextDirection.rtl,
                                  controller: controller,
                                  focusNode: focusNode,
                                  autofocus: false,
                                  style: TextStyle(fontSize: 14),
                                  textAlign: TextAlign.right,
                                  decoration: const InputDecoration(
                                      enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              color: Color(0xff415769),
                                              width: 0.5)

                                      ),
                                      focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              color: Color(0xff415769),
                                              width: 0.5)

                                      ),
                                      isCollapsed: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          vertical: 12, horizontal: 10),

                                      hintText: 'اسم العميل',
                                      hintStyle: TextStyle(
                                          fontSize: 14, color: Colors.black54)
                                  )),
                            );
                          },
                          //   **************
                          itemBuilder: (context, dealer) {
                            final x = dealer;
                            return ListTile(
                              title: Text("${x.dealerName}", style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontFamily: "alex"),),
                            );
                          },
                          onSelected: (dealer) async {
                            List<DealersBalanceModel> model =
                            await SQLiteDbProvider.db
                                .getDealersBalanceByDealerId(dealer.dealerID);
                            setState(() {
                              PriceSaleIdOfDealerSelected = dealer.salPriceID;
                              print(
                                  "PriceSaleIdOfDealerSelected=$PriceSaleIdOfDealerSelected");

                              controlerDealerName.text = dealer.dealerName;
                              controlerDealerCat.text = dealer.dealerCat;

                              controlerDealerBalance.text =
                                  model[0].balance.toString();
                              FocusScope.of(context).unfocus();
                              GlobalVariables.hdrReturn[0].dealerId = dealer.dealerID;
                              GlobalVariables.hdrReturn[0].dealerIDSqlite =
                                  dealer.dealerIDSqlite;
                              GlobalVariables.hdrReturn[0].dealerName =
                                  dealer.dealerName;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 7),
                    ],
                  ),
                ),

                Container(
                  height: 45,
                  width: double.infinity,
                  color: Color(0xff5D8AA8),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Expanded(
                      //   child: Text("5", textAlign: TextAlign.center),
                      //   flex: 5,
                      // ),
                      Expanded(
                        flex: 23,
                        child: Text("الإجمالي", textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white,
                              fontFamily: "alex",
                              fontWeight: FontWeight.w400,
                              fontSize: 14),),
                      ),
                      Expanded(
                        flex: 12,
                        child: Text("الكمية", textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white,
                              fontFamily: "alex",
                              fontWeight: FontWeight.w400,
                              fontSize: 14),),
                      ),
                      Expanded(
                        flex: 20,
                        child: Text("السعر", textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white,
                              fontFamily: "alex",
                              fontWeight: FontWeight.w400,
                              fontSize: 14),),
                      ),
                      Expanded(
                        flex: 40,
                        child: Text("المنتج", textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white,
                              fontFamily: "alex",
                              fontWeight: FontWeight.w400,
                              fontSize: 14),),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) =>
                          Padding(
                            padding: const EdgeInsets.only(top: 1, bottom: 1),
                            child: buildDtl(context, index),
                          ),
                      itemCount: GlobalVariables.dtlReturn.length),
                ),
                // const Divider(
                //   color: Colors.grey,
                //   thickness: 1,
                // ),
                // Container(
                //   decoration: const BoxDecoration(
                //     border: Border(
                //       bottom: BorderSide(
                //         color: Colors.grey,
                //         width: 2.0,
                //       ),
                //       top: BorderSide(
                //         color: Colors.grey,
                //         width: 2.0,
                //       ),
                //     ),
                //   ),
                //   child: Padding(
                //     padding: const EdgeInsets.all(8.0),
                //     child: Card(
                //       clipBehavior: Clip.antiAliasWithSaveLayer,
                //       elevation: 2.0,
                //       margin: const EdgeInsets.symmetric(
                //         horizontal: 5.0,
                //       ),
                //       color: Colors.grey[200],
                //       child: Padding(
                //         padding: const EdgeInsets.all(0.0),
                //         child: Column(
                //           children: [
                //             Container(
                //               height: 35,
                //               child: Row(
                //                 textDirection: TextDirection.rtl,
                //                 children: [
                //                   const Text(
                //                       textDirection: TextDirection.rtl,
                //                       "صافي الفاتورة"),
                //                   const SizedBox(
                //                     width: 10.0,
                //                   ),
                //                   Expanded(
                //                     child: Container(
                //                         height: 35,
                //                         padding: const EdgeInsets.all(6.0),
                //                         decoration: BoxDecoration(
                //                           border:
                //                               Border.all(color: Colors.black54),
                //                           borderRadius: const BorderRadius.all(
                //                               Radius.circular(
                //                                   5.0) //                 <--- border radius here
                //                               ),
                //                         ),
                //                         child: Text(
                //                             textDirection: TextDirection.rtl,
                //                             GlobalVariables.hdrReturn.isNotEmpty
                //                                 ? GlobalVariables
                //                                     .hdr[0].docNetPrice
                //                                     .toStringAsFixed(2)
                //                                 : "0.00")),
                //                   ),
                //                   const SizedBox(
                //                     width: 10.0,
                //                   ),
                //                   const Text(
                //                       textDirection: TextDirection.rtl,
                //                       "عدد القطع"),
                //                   const SizedBox(
                //                     width: 10.0,
                //                   ),
                //                   Expanded(
                //                     child: Container(
                //                         height: 35,
                //                         padding: const EdgeInsets.all(6.0),
                //                         decoration: BoxDecoration(
                //                           border:
                //                               Border.all(color: Colors.black54),
                //                           borderRadius: const BorderRadius.all(
                //                               Radius.circular(
                //                                   5.0) //                 <--- border radius here
                //                               ),
                //                         ),
                //                         child: Text(
                //                             textDirection: TextDirection.rtl,
                //                             GlobalVariables.hdrReturn.isNotEmpty
                //                                 ? GlobalVariables.hdrReturn[0].qnt
                //                                     .toStringAsFixed(2)
                //                                 : "0.00")),
                //                   ),
                //                 ],
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                // const Divider(
                //   color: Colors.grey,
                //   thickness: 1,
                // ),
                // Padding(
                //   padding: const EdgeInsets.symmetric(horizontal: 5),
                //   child: Container(
                //     height: 40,
                //     width: double.infinity,
                //     color: const Color.fromARGB(255, 226, 226, 226),
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Text(
                //           GlobalVariables.hdrReturn.isNotEmpty
                //               ? GlobalVariables.hdrReturn[0].tafqeet
                //               : "",
                //           textAlign: TextAlign.center,
                //           style: TextStyle(fontSize: 10),
                //         )
                //       ],
                //     ),
                //   ),
                // ),
              ],
            )),
        bottomNavigationBar: BottomAppBar(
          height: 60,
          padding: const EdgeInsets.all(0),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff415769),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0)
                      )
                  ),
                  onPressed: () {


                  },


                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Padding(padding: EdgeInsets.only(top: 5)),

                      const Text("عدد القطع", style: TextStyle(fontSize: 14.5,
                          color: Colors.white,
                          fontFamily: "alex",
                          fontWeight: FontWeight.w500),),
                      Padding(padding: EdgeInsets.only(top: 5)),
                      GlobalVariables.hdrReturn.isNotEmpty && GlobalVariables.hdrReturn[0].serialID != 0 ? Text(textDirection: TextDirection.rtl,
                        GlobalVariables.hdrReturn.isNotEmpty
                            ? calculateReturnQuantity()
                            .toStringAsFixed(2)
                            : "0.00",
                        style: const TextStyle(fontSize: 16,
                            color: Colors.white,
                            fontFamily: "alex",
                            fontWeight: FontWeight.w500),) :
                     Text(textDirection: TextDirection.rtl,
                          GlobalVariables.hdrReturn.isNotEmpty
                          ? GlobalVariables.hdrReturn[0].qnt
                          .toStringAsFixed(2)
                            : "0.00",
                       style: const TextStyle(fontSize: 16,
                       color: Colors.white,
                        fontFamily: "alex",
                      fontWeight: FontWeight.w500),),
                      Padding(padding: EdgeInsets.only(top: 5)),

                    ],
                  ),
                ),
              ),
              Expanded(

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff009579),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0)
                      )
                  ),
                  onPressed: () {

                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(padding: EdgeInsets.only(top: 5)),
                      const Text("صافي الفاتورة", style: TextStyle(
                          fontSize: 14.5,
                          color: Colors.white,
                          fontFamily: "alex",
                          fontWeight: FontWeight.w500),),
                      Padding(padding: EdgeInsets.only(top: 5)),
                      GlobalVariables.hdrReturn.isNotEmpty &&  GlobalVariables.hdrReturn[0].serialID != 0 ?     Text(
                        textDirection: TextDirection.rtl,
                        GlobalVariables.hdrReturn.isNotEmpty
                            ? calculateReturnNetPrice()
                            .toStringAsFixed(2)
                            : "0.00",
                        style: TextStyle(fontSize: 16,
                            color: Colors.white,
                            fontFamily: "alex",
                            fontWeight: FontWeight.w500),) : Text(
                        textDirection: TextDirection.rtl,
                        GlobalVariables.hdrReturn.isNotEmpty
                            ? GlobalVariables
                            .hdrReturn[0].docNetPrice
                            .toStringAsFixed(2)
                            : "0.00",
                        style: TextStyle(fontSize: 16,
                            color: Colors.white,
                            fontFamily: "alex",
                            fontWeight: FontWeight.w500),)
                    ],
                  ),
                ),
              ),
              // Expanded(
              //   child: ElevatedButton(
              //     style: ElevatedButton.styleFrom(
              //         backgroundColor: const Color(0xff415769),
              //         shape: RoundedRectangleBorder(
              //             borderRadius: BorderRadius.circular(0)
              //         )
              //     ),
              //     onPressed: (){
              //
              //
              //     },
              //
              //
              //     child: Column(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //
              //       children: [
              //         Padding(padding: EdgeInsets.only(top: 5)),
              //
              //         const Text("رصيد",style: TextStyle(fontSize: 14.5,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500),),
              //         Padding(padding: EdgeInsets.only(top: 5)),
              //         Text(textDirection: TextDirection.rtl,
              //           GlobalVariables.hdrReturn.isNotEmpty
              //               ? controlerDealerBalance.text
              //
              //               : "0.00",style: const TextStyle(fontSize: 16,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500),),
              //         Padding(padding: EdgeInsets.only(top: 5)),
              //
              //       ],
              //     ),
              //   ),
              // ),

            ],
          ),
        ),
      ),
    );
  }


  Future openBarcode() async {
    String? barcodeScanRes;

    // await Permission.camera.request();
    // String? barcode = await scanner.scan();
    barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
      '#ff6666',
      'Cancel',
      true,
      ScanMode.BARCODE,
    );

    if (barcodeScanRes != null) {
      List<PosTblBarcodeDtl> item_1 =
      await SQLiteDbProvider.db.getItemByBarcode(barcodeScanRes);
      List<SCTblItemsModel> item2 =
      await SQLiteDbProvider.db.getItemByID(item_1[0].itemId);
      //   addItemOrIncrementQuantityManual();
      int index = GlobalVariables.dtlReturn.indexWhere((item) =>
      item.itemId == item2[0].itemID);

      if (index != -1) {
        // If the item exists, increment its quantity
        setState(() {
          GlobalVariables.dtlReturn[index].quantity += 1;
          calc();
        });
      } else {
        // If the item does not exist, add it to the list with quantity 1

        addItemToGrid(
            item2[0], item_1[0].unitId, item_1[0].codeDtl, item_1[0].barcode);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(' باركود المنتج غير صالح ',
            style: TextStyle(fontSize: 14, fontFamily: "alex"),),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.red,
          // action: SnackBarAction(
          //   label: 'Undo',
          //   onPressed: () {
          //     // Code to execute.
          //   },
          // ),
        ),
      );
    }
  }


  Future<void> addItemToGrid(SCTblItemsModel item,
      [int barcodeUnitID = 0, String codeDtl = '', String barcode = '', qty = 1]) async {
    try {
      List<FillSearchModel> fillSearch = await SQLiteDbProvider.db
          .getAllItemDataByID(item.itemID, agent.branchID,
          PriceSaleIdOfDealerSelected, barcodeUnitID);
      print(fillSearch[0].toString());
      late double model;
      late num stockChange;
      //////////////////////////////////
      if (CacheHelper.getData(key: "ConnectionMode") == true) {
        model = await SQLiteDbProvider.db
            .fillSCTblItemStocksById(agent.branchID, fillSearch[0].itemID);
      }

      print(CacheHelper.getData(key: "ConnectionMode"));
      //print(model.toString());
      //////////////////here wherw ////////////////////
// Future <num>change()async{
//    if( CacheHelper.getData(key: "ConnectionMode")) {
//       model= await SQLiteDbProvider.db.fillSCTblItemStocksById(agent.branchID,GlobalVariables.dtlReturn[index].itemId);
//       stockChange=  model[0].currentStock;
//       print(stockChange);
//    // print(model[0].currentStock);

//     }
//     return stockChange;

//CacheHelper.getData(key: "ConnectionMode") ?model[0].currentStock  :
      print(CacheHelper.getData(key: "ConnectionMode"));


      // var x=GlobalVariables.dtlReturn.firstWhere((element) => element.itemId==item.itemID);
      PosTblSalesDtlModel dtl1 = PosTblSalesDtlModel(
          recId: GlobalVariables.dtlReturn.length + 1,
          serialId: GlobalVariables.hdrReturn[0].serialID ?? 0,
          serialIdSqlite: GlobalVariables.hdrReturn[0].serialIdSqlite,
          codeDtl: codeDtl == "" ? getCodeDtl(item.itemID.toString()) : codeDtl,
          branchIdDtl: agent.branchID,
          barCode: barcode,
          itemId: item.itemID,
          quantity: qty,
          stockQuantity: CacheHelper.getData(key: "ConnectionMode") == true
              ? model
              : fillSearch[0].currentStock,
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
      FocusScope.of(context).unfocus();
      setState(() {
        controlerItemName.text = "";
        GlobalVariables.dtlReturn.add(dtl1);
        print(fillSearch[0].priceOrder);
        calc();
      });
    } catch (e) {
      print(e.toString());
    }
  }

  Widget buildDtl(BuildContext context, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Container(

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: 23,
              child: getGesture(
                  index,
                  Text(GlobalVariables.dtlReturn[index].netPrice.toStringAsFixed(2),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "alex",
                        fontWeight: FontWeight.w400,
                        fontSize: 15),)),
            ),
            Expanded(
              flex: 12,
              child: getGesture(
                  index,
                  Text(GlobalVariables.dtlReturn[index].quantity.toStringAsFixed(2),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "alex",
                        fontWeight: FontWeight.w400,
                        fontSize: 15),)),
            ),
            Expanded(
              flex: 20,
              child: getGesture(
                  index,
                  Text(GlobalVariables.dtlReturn[index].itemPrice.toStringAsFixed(2),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "alex",
                        fontWeight: FontWeight.w400,
                        fontSize: 15),)),
            ),
            Expanded(
              flex: 40,
              child: getGesture(
                  index,
                  Text(
                    GlobalVariables.dtlReturn[index].itemName,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    style: TextStyle(fontFamily: "alex",
                        fontWeight: FontWeight.w400,
                        fontSize: 14),
                  )),
            ),
          ],
        ),
      ),
    );
  }

  void goBack() {
    if (GlobalVariables.hdrReturn[0].serialID != 0) {
      showExitDialog(context, onPressedNo: () {
        Navigator.of(context).pop();
      }, onPressedYes: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
        GlobalVariables.hdrReturn = [];
        GlobalVariables.dtlReturn = [];
      },);
    } else {
      Navigator.of(context).pop();

      // Navigator.pushReplacementNamed(context, HomeNewScreen.route);

    }
  }

  String getCodeDtl(String itemCode) {
    return "${itemCode}0000000000";
  }

  Widget getGesture(int index, Widget x) {
    return GestureDetector(
      onTap: () async{
        controlerItemPrice.text =
            GlobalVariables.dtlReturn[index].itemPrice.toString();
        controlerQuantity.text = GlobalVariables.dtlReturn[index].quantity.toString();
        controlerTotalPrice.text =
            GlobalVariables.dtlReturn[index].totalPrice.toString();
        controlerDiscVal.text = GlobalVariables.dtlReturn[index].discvDtl.toString();
        controlerDiscPer.text = GlobalVariables.dtlReturn[index].discPDtl.toString();
        controlerNote.text = GlobalVariables.dtlReturn[index].salesDtlNote.toString();
        controlerPriceId.text = GlobalVariables.dtlReturn[index].priceID.toString();
        pos_Units_data = await SQLiteDbProvider.db.getItemUnitsData(GlobalVariables.dtlReturn[index].itemId);

        final result = await showDialog(
          context: context,
          builder: (BuildContext context) => itemDtlDialog(
            context,
            index,
            GlobalVariables.dtlReturn[index].priceID,
            onUpdated: () {
              setState(() {});
            },
          ),
        );

        if (result == true) {
          setState(() {
            // هنا يتم إعادة بناء الواجهة بعد الحذف من الـ dialog
          });
        }
      },
      child: x,
    );
  }

  Widget getGestureHdr(Widget x) {
    return GestureDetector(
      onTap: () async {
        if (GlobalVariables.hdrReturn.isEmpty) {
          PosTblSalesModel hdr1 = PosTblSalesModel(
              serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(4));
          GlobalVariables.hdrReturn.add(hdr1);
        }
        PosTblSalesModel hdr = GlobalVariables.hdrReturn[0];
        controlerTotal.text = hdr.docTotal.toString();
        controlerDisc.text = hdr.discP.toString();
        controlerDisv.text = hdr.discV.toString();
        controlerPaid.text = hdr.monyCash.toString();
        controlerRest.text = (hdr.docNetPrice - hdr.monyCash).toString();
        controlerDealerName.text = hdr.dealerName;
        selectedPayKind = hdr.payKind;
        showDialog(
            context: context,
            builder: (BuildContext context) =>
                StatefulBuilder(
                    builder: (context, StateSetter setState) =>
                        AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(0)),
                          content: SingleChildScrollView(
                            child: Column(
                                textDirection: TextDirection.rtl,
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[

                                      const Text(
                                        'اجل',
                                        style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,fontFamily: "alex"),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Radio(
                                          activeColor: Colors.blue,
                                          value: PayKind.visa,
                                          groupValue: _payKind,
                                          onChanged: (PayKind? value) {
                                            setState(
                                                  () {
                                                paykindchecker = true;
                                                _payKind = value;
                                                GlobalVariables.hdrReturn[0].payKind = 5;
                                                selectedPayKind = 5;
                                                print(
                                                    "PayKind Value :  ${GlobalVariables.hdrReturn[0].payKind}");
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                      const Text(
                                        'بطاقة',
                                        style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,fontFamily: "alex"),
                                      ),

                                      Expanded(
                                        flex: 1,
                                        child: Radio(
                                          activeColor: Colors.blue,
                                          value: PayKind.agel,
                                          groupValue: _payKind,
                                          onChanged: (PayKind? value) {
                                            setState(
                                                  () {
                                                paykindchecker = false;

                                                _payKind = value;
                                                GlobalVariables.hdrReturn[0].payKind = 2;
                                                selectedPayKind = 2;
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                      const Text(
                                        'نقدي',
                                        style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,fontFamily: "alex"),
                                      ),

                                      Expanded(
                                        flex: 1,
                                        child: Radio(
                                          activeColor: Colors.blue,
                                          value: PayKind.cash,
                                          groupValue: _payKind,
                                          onChanged: (PayKind? value) {
                                            setState(() {
                                              paykindchecker = false;

                                              _payKind = value;
                                              GlobalVariables.hdrReturn[0].payKind = 1;
                                              selectedPayKind = 1;
                                            });
                                          },
                                        ),
                                      ),

                                    ],
                                  ),
                                  const SizedBox(
                                    height: 10.0,
                                  ),
                                  SizedBox(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.vertical,
                                      padding: EdgeInsets.only(
                                          top: 10, bottom: 10),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment
                                            .end,
                                        children: [
                                          const Text(
                                            textDirection: TextDirection.rtl,
                                            "الإجمالي",
                                            style: TextStyle(fontSize: 13,
                                                fontFamily: "alex"),),
                                          const SizedBox(
                                            height: 12.0,
                                          ),
                                          GlobalVariables.hdrReturn[0].serialID != 0 ? Container(
                                              height: 45,
                                              width: double.infinity,
                                              padding: const EdgeInsets.all(
                                                  12.0),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: Colors.black54,
                                                    width: 0.5),
                                                borderRadius: const BorderRadius
                                                    .all(Radius.circular(
                                                    5.0) //                 <--- border radius here
                                                ),
                                              ),
                                              child: Text(
                                                  textDirection: TextDirection
                                                      .rtl,
                                                  calculateReturnTotal().toString())) : Container(
                                              height: 45,
                                              width: double.infinity,
                                              padding: const EdgeInsets.all(
                                                  12.0),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: Colors.black54,
                                                    width: 0.5),
                                                borderRadius: const BorderRadius
                                                    .all(Radius.circular(
                                                    5.0) //                 <--- border radius here
                                                ),
                                              ),
                                              child: Text(
                                                  textDirection: TextDirection
                                                      .rtl,
                                                  GlobalVariables.hdrReturn[0]
                                                      .docTotal
                                                      .toString())),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 12.0,
                                  ),
                                  SizedBox(

                                      child: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment
                                              .end,
                                          children: [
                                            const Text(
                                              textDirection: TextDirection.rtl,
                                              "الخصم نسبة",
                                              style: TextStyle(
                                                  fontFamily: "alex",
                                                  fontSize: 13),),
                                            const SizedBox(
                                              height: 12.0,
                                            ),

                                            Container(
                                              child: Focus(
                                                child: TextField(
                                                  controller: controlerDisc,
                                                  textDirection: TextDirection
                                                      .rtl,
                                                  showCursor: false,
                                                  style: TextStyle(
                                                      fontFamily: "alex",
                                                      fontSize: 13),
                                                  keyboardType: TextInputType
                                                      .number,
                                                  onTap: () =>
                                                  controlerDisc.selection =
                                                      TextSelection(
                                                          baseOffset: 0,
                                                          extentOffset: controlerDisc
                                                              .value.text
                                                              .length),
                                                  onChanged: (text) {
                                                    setState(() {
                                                      GlobalVariables.hdrReturn[0]
                                                          .discP =
                                                          double.parse(text);
                                                    });
                                                  },
                                                  decoration: InputDecoration(
                                                      prefixIcon: Icon(
                                                          Icons.percent),
                                                      isCollapsed: true,
                                                      contentPadding: EdgeInsets
                                                          .symmetric(
                                                          vertical: 10,
                                                          horizontal: 5),
                                                      enabledBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(
                                                              color: Colors
                                                                  .black54,
                                                              width: 0.5)
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(
                                                              color: Colors
                                                                  .black54,
                                                              width: 0.5)

                                                      )

                                                  ),

                                                ),
                                                onFocusChange: (hasFocus) {
                                                  if (hasFocus == false) {
                                                    FocusScope.of(context)
                                                        .unfocus();
                                                    calc();
                                                  }
                                                },
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 20.0,
                                            ),
                                            const Text(
                                              textDirection: TextDirection.rtl,
                                              "الخصم قيمة",
                                              style: TextStyle(
                                                  fontFamily: "alex",
                                                  fontSize: 13),),
                                            const SizedBox(
                                              height: 12.0,
                                            ),

                                            Container(
                                              child: Focus(
                                                child: TextField(
                                                  controller: controlerDisv,
                                                  textDirection: TextDirection
                                                      .rtl,
                                                  showCursor: false,
                                                  style: TextStyle(
                                                      fontFamily: "alex",
                                                      fontSize: 13),
                                                  keyboardType: TextInputType
                                                      .number,
                                                  onTap: () =>
                                                  controlerDisv.selection =
                                                      TextSelection(
                                                          baseOffset: 0,
                                                          extentOffset: controlerDisv
                                                              .value.text
                                                              .length),
                                                  onChanged: (text) {
                                                    setState(() {
                                                      GlobalVariables.hdrReturn[0]
                                                          .discV =
                                                          double.parse(text);
                                                    });
                                                  },
                                                  decoration: InputDecoration(

                                                      isCollapsed: true,
                                                      contentPadding: EdgeInsets
                                                          .symmetric(
                                                          vertical: 10,
                                                          horizontal: 5),
                                                      enabledBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(
                                                              color: Colors
                                                                  .black54,
                                                              width: 0.5)
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                          borderSide: BorderSide(
                                                              color: Colors
                                                                  .black54,
                                                              width: 0.5)

                                                      )

                                                  ),

                                                ),
                                                onFocusChange: (hasFocus) {
                                                  if (hasFocus == false) {
                                                    FocusScope.of(context)
                                                        .unfocus();
                                                    calc();
                                                  }
                                                },
                                              ),
                                            )
                                          ],
                                        ),
                                      )
                                  ),
                                  const SizedBox(
                                    height: 20.0,
                                  ),
                                  paykindchecker == true
                                      ? SizedBox(
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        textDirection: TextDirection.rtl,
                                        children: [
                                          const Text(
                                            textDirection: TextDirection.rtl,
                                            "المدفوع",
                                            style: TextStyle(fontSize: 13,
                                                fontFamily: "alex"),),
                                          const SizedBox(
                                            height: 12.0,
                                          ),
                                          Focus(
                                            child: TextField(
                                              controller: controlerPaid,
                                              textDirection:
                                              TextDirection.rtl,
                                              showCursor: false,
                                              keyboardType:
                                              TextInputType.number,
                                              onTap: () =>
                                              controlerPaid.selection =
                                                  TextSelection(
                                                      baseOffset: 0,
                                                      extentOffset:
                                                      controlerPaid
                                                          .value
                                                          .text
                                                          .length),
                                              onChanged: (text) {
                                                setState(() {
                                                  GlobalVariables
                                                      .hdrReturn[0].monyCash =
                                                      double.parse(text);
                                                });
                                              },
                                              decoration: const InputDecoration(
                                                  contentPadding: EdgeInsets
                                                      .symmetric(vertical: 10,
                                                      horizontal: 5),
                                                  isCollapsed: true,
                                                  enabledBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Colors.black54,
                                                          width: 0.5)
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Colors.black54,
                                                          width: 0.5)


                                                  )
                                              ),
                                            ),
                                            onFocusChange: (hasFocus) {
                                              if (hasFocus == false) {
                                                FocusScope.of(context)
                                                    .unfocus();
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                      : const SizedBox(
                                    height: 0.0,
                                  ),
                                  const SizedBox(
                                    height: 20.0,
                                  ),
                                  paykindchecker == true
                                      ? SizedBox(
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        textDirection: TextDirection.rtl,
                                        children: [
                                          const Text(
                                            textDirection: TextDirection.rtl,
                                            "الباقي",
                                            style: TextStyle(fontSize: 13,
                                                fontFamily: "alex"),),
                                          const SizedBox(
                                            height: 12.0,
                                          ),
                                          Container(
                                              height: 45,
                                              width: double.infinity,
                                              padding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 10, horizontal: 5),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: Colors.black54,
                                                    width: 0.5),
                                                borderRadius: const BorderRadius
                                                    .all(Radius.circular(
                                                    5.0) //                 <--- border radius here
                                                ),
                                              ),
                                              child: Text(
                                                  textDirection:
                                                  TextDirection.rtl,
                                                  (GlobalVariables.hdrReturn[0]
                                                      .docNetPrice -
                                                      GlobalVariables
                                                          .hdrReturn[0]
                                                          .monyCash)
                                                      .toStringAsFixed(2))),
                                        ],
                                      ),
                                    ),
                                  )
                                      : const SizedBox(
                                    height: 0.0,
                                  ),
                                  const SizedBox(
                                    height: 20.0,
                                  ),
                                  Row(children: [
                                    Expanded(
                                      child: TypeAheadField<PosTblDealersModel>(
                                        hideOnEmpty: true,
                                        hideOnSelect: true,
                                        hideWithKeyboard: true,
                                        hideOnUnfocus: true,
                                        controller: controlerDealerName,
                                        suggestionsCallback: (pattern) async {
                                          if (pattern.length > 1) {
                                            return await SQLiteDbProvider.db
                                                .getDealerByName(pattern);
                                          } else {
                                            return [];
                                          }
                                        },
                                        builder: (context, controller,
                                            focusNode) {
                                          return SingleChildScrollView(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment
                                                    .end,
                                                children: [
                                                  Text('اسم العميل',
                                                    style: TextStyle(
                                                        fontSize: 13,
                                                        fontFamily: "alex"),),
                                                  SizedBox(height: 12,),
                                                  TextFormField(
                                                      textDirection: TextDirection
                                                          .rtl,
                                                      controller: controller,
                                                      focusNode: focusNode,
                                                      autofocus: false,
                                                      style: TextStyle(
                                                          fontSize: 13),
                                                      decoration: const InputDecoration(
                                                          isCollapsed: true,
                                                          contentPadding: EdgeInsets
                                                              .symmetric(
                                                              vertical: 10,
                                                              horizontal: 5),
                                                          enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(
                                                                  color: Colors
                                                                      .black54,
                                                                  width: 0.5)
                                                          ),
                                                          focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(
                                                                  color: Colors
                                                                      .black54,
                                                                  width: 0.5)
                                                          )
                                                      )),
                                                ],
                                              )
                                          );
                                        },
                                        itemBuilder: (context, dealer) {
                                          final x = dealer;
                                          return ListTile(
                                            title: Text(x.dealerName),
                                          );
                                        },
                                        onSelected: (dealer) async {
                                          setState(() {
                                            controlerDealerName.text =
                                                dealer.dealerName;
                                            FocusScope.of(context).unfocus();
                                            GlobalVariables.hdrReturn[0].dealerId =
                                                dealer.dealerID;
                                            GlobalVariables.hdrReturn[0]
                                                .dealerIDSqlite =
                                                dealer.dealerIDSqlite;
                                            GlobalVariables.hdrReturn[0].dealerName =
                                                dealer.dealerName;
                                            GlobalVariables.defaultPriceId =
                                                dealer.priceListID;
                                          });
                                        },
                                      ),
                                    ),
                                  ]),
                                  const SizedBox(
                                    height: 20.0,
                                  ),
                                  SizedBox(
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        textDirection: TextDirection.rtl,
                                        children: [
                                          const Text(
                                              textDirection: TextDirection.rtl,
                                              "ملاحظات",
                                              style: TextStyle(fontSize: 13,
                                                  fontFamily: "alex")),
                                          const SizedBox(
                                            height: 12.0,
                                          ),
                                          TextFormField(
                                            controller: controlerHdrNote,
                                            textDirection: TextDirection.rtl,
                                            decoration: InputDecoration(
                                                isCollapsed: true,
                                                contentPadding: EdgeInsets
                                                    .symmetric(vertical: 10,
                                                    horizontal: 5),
                                                enabledBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black54,
                                                        width: 0.5)
                                                ),
                                                focusedBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black54,
                                                        width: 0.5)
                                                )),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10.0,
                                  ),
                                ]),
                          ),
                          actions: <Widget>[
                            // ElevatedButton(
                            //   onPressed: () {
                            //     setState(() {
                            //       // Dtl.remove(dtl);
                            //       calc();
                            //     });
                            //     Navigator.of(context).pop();
                            //   },
                            //   child: const Text('الغاء'),
                            // ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xff009579),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5)
                                  )
                              ),
                              onPressed: () async {
                                setState(() {
                                  GlobalVariables.hdrReturn[0].discP =
                                      double.parse(controlerDisc.text);
                                  GlobalVariables.hdrReturn[0].discV =
                                      double.parse(controlerDisv.text);
                                  GlobalVariables.hdrReturn[0].monyCash =
                                      double.parse(controlerPaid.text);
                                  GlobalVariables.hdrReturn[0].note =
                                      controlerHdrNote.text;
                                  GlobalVariables.hdrReturn[0].payKind =
                                      selectedPayKind;
                                  GlobalVariables.hdrReturn[0].payKind;

                                  calc();
                                });
                                var a = await SQLiteDbProvider.db.readTableData(
                                    "SELECT * FROM SC_TblItemStocks");
                                print(a);

                                Navigator.of(context).pop();
                              },
                              child: const Text('متابعة', style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontFamily: "alex",
                                  fontWeight: FontWeight.w400)),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xff5D8AA8),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5)
                                  )
                              ),
                              onPressed: () async {
                                if (GlobalVariables.hdrReturn.isNotEmpty &&
                                    GlobalVariables.dtlReturn.isNotEmpty &&
                                    GlobalVariables.hdrReturn[0].dealerId != null) {
                                  double invoiceAmount = double.parse(controlerTotal.text);
                                  var rest = GlobalVariables.hdrReturn[0]
                                      .docNetPrice -
                                      GlobalVariables
                                          .hdrReturn[0]
                                          .monyCash;
                                  int dealerId = GlobalVariables.hdrReturn[0].dealerId ?? 0; // استخدام 0 كقيمة افتراضية

                                  List<DealersBalanceModel> dealerBalance = await SQLiteDbProvider.db
                                      .getDealersBalanceByDealerId(dealerId);
                                  List<PosTblDealersModel> dealerData = await SQLiteDbProvider.db
                                      .getDealerById(dealerId.toString());


                                  double currentBalance = dealerBalance[0].balance;


                                  double creditLimit = dealerBalance[0].creditLimit;
                                  print('/////${dealerData[0].allowCredit}/////////');


                                  setState(() {
                                    GlobalVariables.hdrReturn[0].docTotal =
                                        double.parse(controlerTotal.text);
                                    GlobalVariables.hdrReturn[0].discP =
                                        double.parse(controlerDisc.text);
                                    GlobalVariables.hdrReturn[0].discV =
                                        double.parse(controlerDisv.text);
                                    GlobalVariables.hdrReturn[0].monyCash =
                                        double.parse(controlerPaid.text);
                                    GlobalVariables.hdrReturn[0].note =
                                        controlerHdrNote.text;
                                    calc();
                                  });

                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (BuildContext context) {
                                      return const Center(
                                        child: CircularProgressIndicator(backgroundColor: Colors.red,),
                                      );
                                    },
                                  );

                                  var checker_Connection_Mode =
                                  CacheHelper.getData(key: "ConnectionMode");

                                  bool result = await InternetConnectionChecker
                                      .instance
                                      .hasConnection;
                                  if (result == true &&
                                      checker_Connection_Mode == true) {
                                    print(
                                        "checker_Connection_Mode_Value=====$checker_Connection_Mode");
                                    print("Value Of Result = $result");
                                    print("========DeforeDone-====");

                                    try {
                                      var response;

// إجبار docType على أن يكون 4 دائمًا
                                      GlobalVariables.hdrReturn[0].docType = 4;

                                      if (GlobalVariables.hdrReturn[0].serialID == 0) {
                                        print('salesreturn ${GlobalVariables.hdrReturn[0].docType}');
                                        for (var hdrr in GlobalVariables.hdrReturn) {
                                          if (hdrr.docType == 4) {
                                            hdrr.docOnID = hdrr.serialID;
                                          }
                                        }



                                        response = await Api.salesInsert(
                                            GlobalVariables.hdrReturn, GlobalVariables.dtlReturn);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('تم اضافة مرتجع البيع بنجاح'),
                                            backgroundColor: Colors.green,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius
                                                    .circular(10)),
                                            duration: Duration(seconds: 3),
                                          ),
                                        );
                                      } else {
                                        print('salesreturn ${GlobalVariables.hdrReturn[0].docType}');
                                        for (var hdrr in GlobalVariables.hdrReturn) {
                                          if (hdrr.docType == 4) {
                                            hdrr.docOnID = hdrr.serialID;
                                          }
                                        }

                                        if (GlobalVariables.hdrReturn[0].serialIdSqlite == 0) {
                                          // إذا كان صفراً، نحصل على قيمة جديدة

                                          var newSerialId = await SQLiteDbProvider.db.getMaxCode(4);
                                          GlobalVariables.hdrReturn[0].serialIdSqlite = newSerialId;

                                          GlobalVariables.hdrReturn[0].serialUser = 0;

                                          for (var element in GlobalVariables.dtlReturn) {
                                            element.serialId = 0;
                                            element.serialIdSqlite = await SQLiteDbProvider.db.getMaxCode(4);
                                          }




                                        }

                                        response = await Api.salesInsert(
                                            GlobalVariables.hdrReturn,
                                            GlobalVariables.dtlReturn);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('تم اضافة مرتجع البيع بنجاح'),
                                            backgroundColor: Colors.green,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius
                                                    .circular(10)),
                                            duration: Duration(seconds: 3),
                                          ),
                                        );
                                      }

                                      if (response[0]["Result"] == "O.K") {
                                        await SQLiteDbProvider.db
                                            .returnupdateListProducts(
                                            GlobalVariables.dtlReturn);

                                        List<PosTblDealersModel> dealerNum;
                                        if (GlobalVariables.hdrReturn[0].dealerId ==
                                            0) {
                                          dealerNum = await SQLiteDbProvider.db
                                              .getDealerByIDSqlite(
                                              GlobalVariables
                                                  .hdrReturn[0].dealerIDSqlite
                                                  .toString());
                                        } else {
                                          dealerNum = await SQLiteDbProvider.db
                                              .getDealerById(GlobalVariables
                                              .hdrReturn[0].dealerId
                                              .toString());
                                        }
                                        setState(() async {
                                          Navigator.pop(context);
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) =>
                                                saveInvoiceDialog(
                                                    Type: 1,
                                                    context: context,
                                                    printEvent: () async {
                                                      Navigator.push(context,
                                                          MaterialPageRoute(
                                                              builder: (
                                                                  context) {
                                                                return BluetoothScreen3333();
                                                              }));
                                                      //       AppNavigator.navigateTo(context, BluetoothScreen3());
                                                      //   await generatePdfAndprint(
                                                      //   DataOfDtl:
                                                      //       GlobalVariables.dtlReturn,
                                                      //   DataOfHdr:
                                                      //       GlobalVariables.hdrReturn,
                                                      // );

                                                      // var userID = GlobalVariables
                                                      //     .hdr[0].userCreate;
                                                      // var agent = GlobalVariables
                                                      //     .hdr[0].agentId;
                                                      // var x = await SQLiteDbProvider
                                                      //     .db
                                                      //     .getMaxCode(2);
                                                      // GlobalVariables.hdrReturn.clear();
                                                      // GlobalVariables.dtlReturn.clear();
                                                      // PosTblSalesModel hdr1 =
                                                      //     PosTblSalesModel(
                                                      //         serialIdSqlite: x,
                                                      //         agentId: agent,
                                                      //         payKind: 1,
                                                      //         userCreate: userID,
                                                      //         createDate:
                                                      //             DateTime.now()
                                                      //                 .toString(),
                                                      //         printCount: 0,
                                                      //         serialID: 0,
                                                      //         docDate:
                                                      //             DateTime.now()
                                                      //                 .toString(),
                                                      //         docCase: 0,
                                                      //         docOn: 0,
                                                      //         docOnID: 0,
                                                      //         refNo: x.toString());
                                                      // GlobalVariables.hdrReturn.add(hdr1);
                                                      // Navigator.pop(context);
                                                    },
                                                    whatsEvent: () async {
                                                      File file =
                                                      await generatePdfAndsendtowhatsapp(
                                                        DataOfDtl:
                                                        GlobalVariables.dtlReturn,
                                                        DataOfHdr:
                                                        GlobalVariables.hdrReturn,
                                                      );
                                                      await WhatsappShare
                                                          .isInstalled(
                                                          package: Package
                                                              .whatsapp)
                                                          .then((val) async {
                                                        await WhatsappShare
                                                            .shareFile(
                                                          phone:
                                                          '2${dealerNum[0]
                                                              .mobile}',
                                                          filePath: [
                                                            (file.path)
                                                          ],
                                                        ).catchError((
                                                            error) {});
                                                      });
                                                      var userID = GlobalVariables
                                                          .hdrReturn[0].userCreate;
                                                      var agent = GlobalVariables
                                                          .hdrReturn[0].agentId;
                                                      var x = await SQLiteDbProvider
                                                          .db
                                                          .getMaxCode(4);
                                                      GlobalVariables.hdrReturn
                                                          .clear();
                                                      GlobalVariables.dtlReturn
                                                          .clear();
                                                      PosTblSalesModel hdr1 =
                                                      PosTblSalesModel(
                                                          serialIdSqlite: x,
                                                          agentId: agent,
                                                          payKind: 1,
                                                          docType: 4,
                                                          userCreate: userID,
                                                          createDate:
                                                          DateTime.now()
                                                              .toString(),
                                                          printCount: 0,
                                                          serialID: 0,
                                                          docDate:
                                                          DateTime.now()
                                                              .toString(),
                                                          docCase: 0,
                                                          docOn: 0,
                                                          docOnID: 0,
                                                          refNo: x.toString());
                                                      GlobalVariables.hdrReturn.add(
                                                          hdr1);
                                                      Navigator.pop(context);
                                                    },
                                                    finishEvent: () async {
                                                      var userID = GlobalVariables
                                                          .hdrReturn[0].userCreate;
                                                      var agent = GlobalVariables
                                                          .hdrReturn[0].agentId;
                                                      var x = await SQLiteDbProvider
                                                          .db
                                                          .getMaxCode(4);
                                                      GlobalVariables.hdrReturn
                                                          .clear();
                                                      GlobalVariables.dtlReturn
                                                          .clear();
                                                      PosTblSalesModel hdr1 =
                                                      PosTblSalesModel(
                                                          serialIdSqlite: x,
                                                          agentId: agent,
                                                          payKind: 1,
                                                          docType: 4,
                                                          userCreate: userID,
                                                          createDate:
                                                          DateTime.now()
                                                              .toString(),
                                                          printCount: 0,
                                                          serialID: 0,
                                                          docDate:
                                                          DateTime.now()
                                                              .toString(),
                                                          docCase: 0,
                                                          docOn: 0,
                                                          docOnID: 0,
                                                          refNo: x.toString());
                                                      GlobalVariables.hdrReturn.add(
                                                          hdr1);
                                                      Navigator.pop(context);
                                                    },
                                                    invoiceNum: GlobalVariables
                                                        .hdrReturn[0].serialIdSqlite
                                                        .toString()),
                                          );
                                          if (_payKind == PayKind.cash) {
                                            await SQLiteDbProvider.db
                                                .returnCashInvoice(GlobalVariables
                                                .hdrReturn[0].docNetPrice);
                                          } else if (_payKind == PayKind.agel) {
                                            //     await SQLiteDbProvider.db.addCashInvoice(
                                            //      GlobalVariables.hdrReturn[0].monyCash);
                                            GlobalVariables.hdrReturn[0].monyCash = 0;

                                            await SQLiteDbProvider.db
                                                .returnBalanceToDealerBalanceById(
                                                GlobalVariables
                                                    .hdrReturn[0].dealerId!,
                                                (GlobalVariables
                                                    .hdrReturn[0].docNetPrice));
                                          } else {
                                            return null;
                                          }

                                          calc();
                                        });
                                      }
                                    } catch (e) {
                                      print(e);
                                    }

                                    // if (response == 200) {
                                    //  GlobalVariables.hdrReturn[0].serialIdSqlite
                                    //   GlobalVariables.hdrReturn[0].dealerId
                                    //  'CREATE TABLE Pos_TblDealers (DealerID INTEGER,StoreId INTEGER,DealerCode TEXT,DealerName TEXT,GlRefID INTEGER,GlRefCode TEXT,DealerCat TEXT,SalPriceID INTEGER,PriceListID INTEGER,AllowCredit INTEGER,CreditLimit NUMERIC,AgentID INTEGER,RegionID INTEGER,Mobile Text,Address Text,Segel Text,TaxCard Text,DealerIDSqlite INTEGER)',

                                    //   GlobalVariables.hdrReturn[0].docTotal =
                                    //       double.parse(controlerTotal.text);
                                    //   GlobalVariables.hdrReturn[0].discP =
                                    //       double.parse(controlerDisc.text);
                                    //   GlobalVariables.hdrReturn[0].monyCash =
                                    //       double.parse(controlerPaid.text);
                                    //   GlobalVariables.hdrReturn[0].note = controlerHdrNote.text;
                                    //   calc();

                                    // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                    //  }
                                  }
                                  else {
                                    int? result = await SQLiteDbProvider.db
                                        .saveSalesInv(
                                        hdr: GlobalVariables.hdrReturn[0],
                                        dtl: GlobalVariables.dtlReturn);
                                    await SQLiteDbProvider.db
                                        .returnupdateListProducts(
                                        GlobalVariables.dtlReturn);

                                    List<PosTblDealersModel> dealerNum;
                                    if (GlobalVariables.hdrReturn[0].dealerId == 0) {
                                      dealerNum = await SQLiteDbProvider.db
                                          .getDealerByIDSqlite(GlobalVariables
                                          .hdrReturn[0].dealerIDSqlite
                                          .toString());
                                    } else {
                                      dealerNum = await SQLiteDbProvider.db
                                          .getDealerById(GlobalVariables
                                          .hdrReturn[0].dealerId
                                          .toString());
                                    }
                                    //   dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrReturn[0].dealerId.toString());
                                    //   if(dealerNum[0] !=0){

                                    // dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrReturn[0].dealerId.toString());
                                    //  print(dealerNum[0].mobile);

                                    // } else if (dealerNum == 0){

                                    // dealerNum= await SQLiteDbProvider.db.getDealerSqliteDealerid (GlobalVariables.hdrReturn[0].dealerIDSqlite.toString());
                                    // print(dealerNum[0].mobile);

                                    // }
                                    print(" Result ============== ${result}");
                                    //  if ( result == 1) {
                                    Navigator.pop(context);
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) =>
                                          saveInvoiceDialog(
                                              Type: 1,
                                              context: context,
                                              printEvent: () async {
                                                //  final pdf =  await generatePdfAndPrinting(
                                                //    DataOfDtl: GlobalVariables.dtlReturn,
                                                //       DataOfHdr: GlobalVariables.hdrReturn,
                                                //       );
                                                Navigator.push(context,
                                                    MaterialPageRoute(
                                                        builder: (context) {
                                                          return BluetoothScreen3333();
                                                        }));

                                                //  AppNavigator.navigateTo(context, PrintPage());
                                                //  AppNavigator.navigateTo(context, BluetoothScreen3());

                                                // var userID = GlobalVariables
                                                //     .hdr[0].userCreate;
                                                // var agent =
                                                //     GlobalVariables.hdrReturn[0].agentId;
                                                // var x = await SQLiteDbProvider.db
                                                //     .getMaxCode(2);
                                                // GlobalVariables.hdrReturn.clear();
                                                // GlobalVariables.dtlReturn.clear();
                                                // PosTblSalesModel hdr1 =
                                                //     PosTblSalesModel(
                                                //         serialIdSqlite: x,
                                                //         agentId: agent,
                                                //         payKind: 1,
                                                //         userCreate: userID,
                                                //         createDate: DateTime.now()
                                                //             .toString(),
                                                //         printCount: 0,
                                                //         serialID: 0,
                                                //         docDate: DateTime.now()
                                                //             .toString(),
                                                //         docCase: 0,
                                                //         docOn: 0,
                                                //         docOnID: 0,
                                                //         refNo: x.toString());
                                                // GlobalVariables.hdrReturn.add(hdr1);
                                                // Navigator.pop(context);
                                              },
                                              whatsEvent: () async {
                                                File file =
                                                await generatePdfAndsendtowhatsapp(
                                                  DataOfDtl: GlobalVariables
                                                      .dtlReturn,
                                                  DataOfHdr: GlobalVariables
                                                      .hdrReturn,
                                                );
                                                print(" File Name : ${file
                                                    .path}");
                                                //    print(dealerNum[0].mobile);
                                                await WhatsappShare.isInstalled(
                                                    package: Package.whatsapp)
                                                    .then((val) async {
                                                  await WhatsappShare.shareFile(
                                                    phone:
                                                    '2${dealerNum[0].mobile}',
                                                    //  phone: '201200082076',
                                                    filePath: ["${file.path}"],
                                                  ).catchError((error) {
                                                    print(error.toString());
                                                  });
                                                });
                                                var userID = GlobalVariables
                                                    .hdrReturn[0].userCreate;
                                                var agent =
                                                    GlobalVariables.hdrReturn[0]
                                                        .agentId;
                                                var x = await SQLiteDbProvider
                                                    .db
                                                    .getMaxCode(4);
                                                GlobalVariables.hdrReturn.clear();
                                                GlobalVariables.dtlReturn.clear();
                                                PosTblSalesModel hdr1 =
                                                PosTblSalesModel(
                                                    serialIdSqlite: x,
                                                    agentId: agent,
                                                    payKind: 1,
                                                    docType: 4,
                                                    userCreate: userID,
                                                    createDate: DateTime.now()
                                                        .toString(),
                                                    printCount: 0,
                                                    serialID: 0,
                                                    docDate: DateTime.now()
                                                        .toString(),
                                                    docCase: 0,
                                                    docOn: 0,
                                                    docOnID: 0,
                                                    refNo: x.toString());
                                                GlobalVariables.hdrReturn.add(hdr1);
                                                Navigator.pop(context);
                                              },
                                              finishEvent: () async {
                                                var userID = GlobalVariables
                                                    .hdrReturn[0].userCreate;
                                                var agent =
                                                    GlobalVariables.hdrReturn[0]
                                                        .agentId;
                                                var x = await SQLiteDbProvider
                                                    .db
                                                    .getMaxCode(4);
                                                GlobalVariables.hdrReturn.clear();
                                                GlobalVariables.dtlReturn.clear();
                                                PosTblSalesModel hdr1 =
                                                PosTblSalesModel(
                                                    serialIdSqlite: x,
                                                    agentId: agent,
                                                    payKind: 1,
                                                    docType: 4,
                                                    userCreate: userID,
                                                    createDate: DateTime.now()
                                                        .toString(),
                                                    printCount: 0,
                                                    serialID: 0,
                                                    docDate: DateTime.now()
                                                        .toString(),
                                                    docCase: 0,
                                                    docOn: 0,
                                                    docOnID: 0,
                                                    refNo: x.toString());
                                                GlobalVariables.hdrReturn.add(hdr1);
                                                Navigator.pop(context);
                                              },
                                              invoiceNum: GlobalVariables
                                                  .hdrReturn[0].serialIdSqlite
                                                  .toString()),
                                    );
                                    if (_payKind == PayKind.cash) {
                                      await SQLiteDbProvider.db.returnCashInvoice(
                                          GlobalVariables.hdrReturn[0].docNetPrice);
                                    } else if (_payKind == PayKind.agel) {
                                      // await SQLiteDbProvider.db.addCashInvoice(
                                      //   GlobalVariables.hdrReturn[0].monyCash);
                                      GlobalVariables.hdrReturn[0].monyCash = 0;

                                      await SQLiteDbProvider.db
                                          .returnBalanceToDealerBalanceById(
                                          GlobalVariables.hdrReturn[0].dealerId!,
                                          (GlobalVariables.hdrReturn[0].docNetPrice));
                                    } else if (_payKind == PayKind.visa) {}

                                    calc();
                                    //   }
                                    // }else {
                                    //   print("Wrong happen");

                                    // }
                                  }
                                  //  } else  if (GlobalVariables.dtlReturn.isEmpty && GlobalVariables.hdrReturn.isEmpty){
                                  //               AwesomeDialog(
                                  //                     context: context,
                                  //                     dialogType: DialogType.error,
                                  //                     headerAnimationLoop: false,
                                  //                     animType: AnimType.bottomSlide,
                                  //                     title: 'تنبيه',
                                  //                     desc: "برجاء اختيار الاصناف و العميل ",
                                  //                     buttonsTextStyle: const TextStyle(
                                  //                         color: Colors.black),
                                  //                     showCloseIcon: true,
                                  //                     btnOkOnPress: () {
                                  //                       Navigator.pop(context);
                                  //                     },
                                  //                   ).show();

                                  //  } else if (GlobalVariables.dtlReturn.isEmpty ) {
                                  //       AwesomeDialog(
                                  //                     context: context,
                                  //                     dialogType: DialogType.error,
                                  //                     headerAnimationLoop: false,
                                  //                     animType: AnimType.bottomSlide,
                                  //                     title: 'تنبيه',
                                  //                     desc: ' برجاء اختيار الاصناف ',
                                  //                     buttonsTextStyle: const TextStyle(
                                  //                         color: Colors.black),
                                  //                     showCloseIcon: true,
                                  //                     btnOkOnPress: () {
                                  //                       Navigator.pop(context);
                                  //                     },
                                  //                   ).show();

                                  //  } else if (GlobalVariables.hdrReturn[0].dealerId == null ){
                                  //    AwesomeDialog(
                                  //                     context: context,
                                  //                     dialogType: DialogType.error,
                                  //                     headerAnimationLoop: false,
                                  //                     animType: AnimType.bottomSlide,
                                  //                     title: 'تنبيه',
                                  //                     desc: 'برجاء اختيار العميل اولاً',
                                  //                     buttonsTextStyle: const TextStyle(
                                  //                         color: Colors.black),
                                  //                     showCloseIcon: true,
                                  //                     btnOkOnPress: () {
                                  //                       Navigator.pop(context);
                                  //                     },
                                  //                   ).show();
                                }
                              },
                              child: const Text('حفظ', style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontFamily: "alex",
                                  fontWeight: FontWeight.w400),),
                            ),
                          ],
                        )));
      },
      child: x,
    );
  }

  var controlerItemName = TextEditingController();
  var controlerDealerName = TextEditingController();
  var controlerDealerCat = TextEditingController();

  var controlerDealerBalance = TextEditingController();

  var controlerItemPrice = TextEditingController();
  var controlerQuantity = TextEditingController();
  var controlerTotalPrice = TextEditingController();
  var controlerDiscVal = TextEditingController();
  var controlerDiscPer = TextEditingController();
  var controlerNote = TextEditingController();
  var controlerTotal = TextEditingController();
  var controlerDisc = TextEditingController();
  var controlerDisv = TextEditingController();

  var controlerPaid = TextEditingController();
  var controlerRest = TextEditingController();
  var controlerHdrNote = TextEditingController();
  var controlerPriceId = TextEditingController();

  Widget itemDtlDialog(BuildContext context, int index, int priceId, {required VoidCallback onUpdated}) {
    bool ischange = false;
    late List<SCTblItemPricesModel> x;
    late List<SCTblItemStocksModel> model;
    late num stockChange;
//   model = await SQLiteDbProvider.db.fillSCTblItemStocksById( agent.branchID,GlobalVariables.dtlReturn[index].itemId);
//    print(model.toString());
// Future <num>change()async{
//    if( CacheHelper.getData(key: "ConnectionMode")) {
//       model= await SQLiteDbProvider.db.fillSCTblItemStocksById(agent.branchID,GlobalVariables.dtlReturn[index].itemId);
//       stockChange=  model[0].currentStock;
//       print(stockChange);
//    // print(model[0].currentStock);

//     }
//     return stockChange;

// }

    for (PosPricesModel model in pos_prices_data) {
      if (model.priceId == GlobalVariables.dtlReturn[index].priceID) {
        selectedPriceModel = model;
      }
    }

    // if (priceID == 1001) {
    //   selectedPriceModel = pos_prices_data[0];
    // } else if (priceID == 1002) {
    //   selectedPriceModel = pos_prices_data[1];
    // } else if (priceID == 1003) {
    //   selectedPriceModel = pos_prices_data[2];
    // } else if (priceID == 1004) {
    //   selectedPriceModel = pos_prices_data[3];
    // } else if (priceID == 1005) {
    //   selectedPriceModel = pos_prices_data[4];
    // } else {
    //   selectedPriceModel = pos_prices_data[5];
    // }
    return StatefulBuilder(
      builder: (context, StateSetter setState) =>
          AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0)
            ),
            title: Text(
              textDirection: TextDirection.rtl,
              GlobalVariables.dtlReturn[index].itemName,
              style: TextStyle(fontSize: 15, fontFamily: "alex"),
              textAlign: TextAlign.center,),
            content: SingleChildScrollView(
              child: Column(
                textDirection: TextDirection.rtl,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: 20,),
                  const Text(
                    "خطة التسعير",
                    style: TextStyle(fontSize: 13.5, fontFamily: "alex"),
                  ),
                  SizedBox(height: 5,),

                  DropdownButtonFormField<PosPricesModel>(
                    value: selectedPriceModel,
                    onChanged: (PosPricesModel? newValue) async {
                      setState(() {
                        selectedPriceModel = newValue;
                        //  print("value ${GlobalVariables.dtlReturn[index].itemId}");
                        GlobalVariables.dtlReturn[index].priceID = newValue!.priceId;
                        GlobalVariables.dtlReturn[index].priceID = newValue.priceId;
                        print("*/*/*/*/*/*/*/*/*/*/*/*/*");
                        print(GlobalVariables.dtlReturn[index].priceID);
                        print("*/*/*/*/*/*/*/*/*/*/*/*/*");
                        print(newValue.priceId);
                        print("*/*/*/*/*/*/*/*/*/*/*/*/*");
                        print(selectedPriceModel?.priceId);
                      });
                      x = await SQLiteDbProvider.db.getItemPriceByPriceId(
                          selectedPriceModel!.priceId,
                          GlobalVariables.dtlReturn[index].itemId);
                      setState(() {
                        GlobalVariables.dtlReturn[index].itemPrice = x[0].itemPrice1;
                        ischange = true;
                        print(" value====*${x[0].itemPrice1}");
                        controlerItemPrice.text = x[0].itemPrice1.toString();
                        print(
                            " value=====********${GlobalVariables.dtlReturn[index]
                                .itemPrice}");
                        print(
                            "Value ===> defaultPriceId == ${GlobalVariables
                                .defaultPriceId}");
                      });
                    },
                    items: pos_prices_data.map((PosPricesModel priceModel) {
                      return DropdownMenuItem<PosPricesModel>(
                        value: priceModel,
                        child: Text(priceModel.priceDisc, style: TextStyle(
                            fontSize: 13.5, fontFamily: "alex"),),
                      );
                    }).toList(),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    child: SingleChildScrollView(
                      child: Column(
                        textDirection: TextDirection.rtl,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 12.0,
                          ),
                          const Text(textDirection: TextDirection.rtl,
                            "الوحدة",
                            style: TextStyle(
                                fontSize: 13, fontFamily: "alex"),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          // Container(
                          //     height: 42,
                          //     width: double.infinity,
                          //     padding: const EdgeInsets.symmetric(
                          //         vertical: 10, horizontal: 5),
                          //     decoration: BoxDecoration(
                          //       border: Border.all(
                          //           color: Colors.black54, width: 0.5),
                          //       borderRadius: const BorderRadius.all(
                          //           Radius.circular(
                          //               5.0) //                 <--- border radius here
                          //       ),
                          //     ),
                          //     child: Text(
                          //       textDirection: TextDirection.rtl,
                          //       GlobalVariables.dtlReturn[index].unitName,
                          //       style: TextStyle(
                          //           fontFamily: "alex", fontSize: 13),)),
                          DropdownButtonFormField<SCTblItemUnitsModel>(
                            value: selectedUnitsModel ?? pos_Units_data.first,
                            onChanged: (SCTblItemUnitsModel? newValue) async {
                              setState(() {
                                selectedUnitsModel = newValue;
                                //  print("value ${GlobalVariables.dtl[index].itemId}");

                                GlobalVariables.dtlReturn[index].unitId = newValue!.unitId;


                              });
                              x = await SQLiteDbProvider.db.getItemPriceByUnitId(
                                  selectedPriceModel!.priceId,
                                  GlobalVariables.dtlReturn[index].itemId,newValue!.recId);
                              setState(() {
                                if(newValue.recId == 1){
                                  GlobalVariables.dtlReturn[index].itemPrice = x[0].itemPrice1;
                                  controlerItemPrice.text = x[0].itemPrice1.toString();
                                }
                                else if(newValue.recId == 2){
                                  GlobalVariables.dtlReturn[index].itemPrice = x[0].itemPrice2;
                                  controlerItemPrice.text = x[0].itemPrice2.toString();
                                }
                                else if(newValue.recId == 3){
                                  GlobalVariables.dtlReturn[index].itemPrice = x[0].itemPrice3;
                                  controlerItemPrice.text = x[0].itemPrice3.toString();
                                }
                                GlobalVariables.dtlReturn[index].convParm = newValue.convParm;

                                ischange = true;



                              });
                            },
                            items: pos_Units_data.map((SCTblItemUnitsModel priceUnits) {
                              return DropdownMenuItem<SCTblItemUnitsModel>(
                                value: priceUnits,
                                child: Text(
                                  priceUnits.unitName,
                                  style: TextStyle(fontSize: 13.5, fontFamily: "alex"),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  Container(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        textDirection: TextDirection.rtl,
                        children: [
                          const Text(textDirection: TextDirection.rtl,
                            "سعر البيع",
                            style: TextStyle(
                                fontSize: 13, fontFamily: "alex"),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          TextField(
                              controller: controlerItemPrice,
                              textDirection: TextDirection.rtl,
                              showCursor: false,
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                  fontFamily: "alex", fontSize: 14),
                              onTap: () =>
                              controlerItemPrice.selection =
                                  TextSelection(
                                      baseOffset: 0,
                                      extentOffset:
                                      controlerItemPrice.value.text.length),
                              onChanged: (text) {
                                setState(() {
                                  GlobalVariables.dtlReturn[index].itemPrice =
                                      double.parse(text);
                                  ischange = false;
                                });
                              },
                              decoration: InputDecoration(
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 5),
                                  enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Colors.black54, width: 0.5)
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Colors.black54, width: 0.5)
                                  ))
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  Container(
                    child: SingleChildScrollView(
                      child: Column(
                        textDirection: TextDirection.rtl,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(textDirection: TextDirection.rtl,
                            "الكمية",
                            style: TextStyle(
                                fontSize: 13, fontFamily: "alex"),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          Container(
                            child: Focus(
                              child: TextField(
                                  controller: controlerQuantity,
                                  textDirection: TextDirection.rtl,
                                  showCursor: false,
                                  keyboardType: TextInputType.number,
                                  onTap: () =>
                                  controlerQuantity.selection =
                                      TextSelection(
                                          baseOffset: 0,
                                          extentOffset:
                                          controlerQuantity.value.text.length),
                                  onChanged: (text) {
                                    setState(() {
                                      GlobalVariables.dtlReturn[index].quantity =
                                          double.parse(text);
                                    });
                                  },
                                  style: const TextStyle(
                                      fontSize: 13, fontFamily: "alex"),
                                  decoration: const InputDecoration(
                                      isCollapsed: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 5),
                                      enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              color: Colors.black54, width: 0.5)
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              color: Colors.black54, width: 0.5)
                                      ))
                              ),
                              onFocusChange: (hasFocus) {
                                if (hasFocus == false) {
                                  FocusScope.of(context).unfocus();
                                }
                                ;
                              },
                            ),
                          ),
                          const SizedBox(
                            height: 20.0,
                          ),
                          const Text(
                            textDirection: TextDirection.rtl,
                            "اجمالي السعر",
                            style: TextStyle(
                                fontFamily: 'alex', fontSize: 13),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          Container(
                              height: 41,
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 5),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.black54, width: 0.5),
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(
                                        5.0) //                 <--- border radius here
                                ),
                              ),
                              child: Text(
                                  style: TextStyle(
                                      fontSize: 14, fontFamily: "alex"),
                                  textDirection: TextDirection.rtl,
                                  (double.parse(controlerQuantity.text) *
                                      double.parse(controlerItemPrice.text))
                                      .toString())),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  Container(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        textDirection: TextDirection.rtl,
                        children: [
                          const Text(textDirection: TextDirection.rtl,
                            "خصم قيمة",
                            style: TextStyle(
                                fontFamily: "alex", fontSize: 13),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          Focus(
                            child: TextField(
                                style: const TextStyle(
                                    fontSize: 14.0,
                                    fontFamily: "alex"
                                ),
                                controller: controlerDiscVal,
                                textDirection: TextDirection.rtl,
                                showCursor: false,
                                keyboardType: TextInputType.number,
                                onTap: () =>
                                controlerDiscVal.selection =
                                    TextSelection(
                                        baseOffset: 0,
                                        extentOffset:
                                        controlerDiscVal.value.text.length),
                                onChanged: (text) {
                                  setState(() {
                                    GlobalVariables.dtlReturn[index].discvDtl =
                                        double.parse(text);
                                  });
                                },
                                decoration: const InputDecoration(
                                    isCollapsed: true,
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 5),
                                    enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.black54, width: 0.5)
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.black54, width: 0.5)
                                    ))
                            ),
                            onFocusChange: (hasFocus) {
                              if (hasFocus == false) {
                                FocusScope.of(context).unfocus();
                              }
                              ;
                            },
                          ),
                          const SizedBox(
                            height: 20.0,
                          ),
                          const Text(textDirection: TextDirection.rtl,
                            "خصم نسبة",
                            style: TextStyle(
                                fontFamily: "alex", fontSize: 13),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          TextField(
                              style: const TextStyle(
                                  fontSize: 14.0,
                                  fontFamily: "alex"
                              ),
                              controller: controlerDiscPer,
                              showCursor: false,
                              keyboardType: TextInputType.number,
                              onTap: () =>
                              controlerDiscPer.selection = TextSelection(
                                  baseOffset: 0,
                                  extentOffset: controlerDiscPer.value.text
                                      .length),
                              onChanged: (text) {
                                setState(() {
                                  GlobalVariables.dtlReturn[index].discPDtl =
                                      double.parse(text);
                                });
                              },
                              decoration: const InputDecoration(
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 5),
                                  enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Colors.black54, width: 0.5)
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Colors.black54, width: 0.5)
                                  ))
                          ),
                          const SizedBox(
                            height: 20.0,
                          ),
                        ],
                      ),
                    ),
                  ),

                  Container(
                    child: SingleChildScrollView(
                      child: Column(
                        textDirection: TextDirection.rtl,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(textDirection: TextDirection.rtl,
                            "ملاحظات",
                            style: TextStyle(
                                fontSize: 13, fontFamily: "alex"),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          TextField(
                            controller: controlerNote,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontSize: 13, fontFamily: "alex"),
                            decoration:
                            const InputDecoration(
                                isCollapsed: true,
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 5),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Colors.black54, width: 0.5)
                                ),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Colors.black54, width: 0.5)
                                )),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  SizedBox(
                    child: SingleChildScrollView(
                      child: Column(
                        textDirection: TextDirection.rtl,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(textDirection: TextDirection.rtl,
                            "رصيد الصنف",
                            style: TextStyle(
                                fontFamily: "alex", fontSize: 13),),
                          const SizedBox(
                            height: 12.0,
                          ),
                          Container(
                              height: 41,
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 5),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.black54, width: 0.5),
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(
                                        5.0) //                 <--- border radius here
                                ),
                              ),
                              child: Text(
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                      fontSize: 14, fontFamily: "alex"),
                                  //  CacheHelper.getData(key: "ConnectionMode") ? stockChange.toString() :
                                  GlobalVariables.dtlReturn[index].stockQuantity
                                      .toString())),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10.0,
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xffBF4F51),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                onPressed: () async {
                  try {
                    print("قبل الحذف: ${GlobalVariables.dtlReturn.length}");
                    setState(() {
                      GlobalVariables.dtlReturn.removeAt(index);
                      calc();
                    });
                    print("بعد الحذف: ${GlobalVariables.dtlReturn.length}");
                    Navigator.of(context).pop(true);
                  } catch (e) {
                    print(e.toString());
                  }
                },
                child: const Text('حذف من الفاتورة', style: TextStyle(
                    fontFamily: "alex", fontSize: 13.5, color: Colors.white),),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff5D8AA8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                onPressed: () async {
                  setState(() {

                      GlobalVariables.dtlReturn[index].itemPrice =
                          double.parse(controlerItemPrice.text);


                    GlobalVariables.dtlReturn[index].quantity =
                        double.parse(controlerQuantity.text);
                    GlobalVariables.dtlReturn[index].totalPrice =
                        double.parse(controlerTotalPrice.text);
                    GlobalVariables.dtlReturn[index].discvDtl =
                        double.parse(controlerDiscVal.text);
                    GlobalVariables.dtlReturn[index].discPDtl =
                        double.parse(controlerDiscPer.text);
                    GlobalVariables.dtlReturn[index].salesDtlNote =
                        controlerNote.text;
                    if (_payKind == PayKind.cash) {
                      setState(() {
                        _payKind = PayKind.cash;
                        GlobalVariables.hdrReturn[0].payKind = 1;
                      });
                    } else if (_payKind == PayKind.agel) {
                      setState(() {
                        _payKind = PayKind.agel;
                        GlobalVariables.hdrReturn[0].payKind = 2;
                      });
                    } else {
                      setState(() {
                        _payKind = PayKind.visa;
                        GlobalVariables.hdrReturn[0].payKind = 5;
                      });
                    }

                    //  selectedPriceModel = pos_prices_data[0];

                    calc();
                  });

                  onUpdated();
                  Navigator.of(context).pop();
                  // print("PayKindFromSql : - ${GlobalVariables.hdrReturn[0].payKind}");
                  print(GlobalVariables.hdrReturn[0].docNetPrice);
                  //  var a=  await SQLiteDbProvider.db.readTableData("SELECT * FROM BoxCash");
                  //  print(a);
                },
                child: const Text('متابعة', style: TextStyle(
                    fontSize: 13.5, fontFamily: "alex", color: Colors.white),),
              ),
            ],
          ),
    );
  }

  double netTot = 0;

  Future<void> calc() async {
    GlobalVariables.hdrReturn[0].qnt = 0;
    netTot = 0;
    for (var i = 0; i < GlobalVariables.dtlReturn.length; i++) {
      GlobalVariables.dtlReturn[i].recId = i + 1;
      GlobalVariables.hdrReturn[0].qnt += GlobalVariables.dtlReturn[i].quantity;
      GlobalVariables.dtlReturn[i].totalCost = GlobalVariables.dtlReturn[i].itemCost *
          GlobalVariables.dtlReturn[i].quantity *
          GlobalVariables.dtlReturn[i].convParm;
      GlobalVariables.dtlReturn[i].totalPrice =
          GlobalVariables.dtlReturn[i].itemPrice * GlobalVariables.dtlReturn[i].quantity;
      GlobalVariables.dtlReturn[i].taxDtlval1 = ((GlobalVariables.dtlReturn[i].totalPrice -
          (GlobalVariables.dtlReturn[i].totalPrice *
              GlobalVariables.dtlReturn[i].discPDtl /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl) *
              GlobalVariables.dtlReturn[i].discPDtl2 /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl2 -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl /
                      100) +
                  GlobalVariables.dtlReturn[i].totAddDtl) *
                  GlobalVariables.dtlReturn[i].discPDtl2 /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl2) *
              GlobalVariables.dtlReturn[i].discPDtl3 /
              100) -
          GlobalVariables.dtlReturn[i].discvDtl -
          GlobalVariables.dtlReturn[i].totDiscDtl +
          GlobalVariables.dtlReturn[i].totAddDtl3) *
          (GlobalVariables.dtlReturn[i].taxDtl1 / 100));

      GlobalVariables.dtlReturn[i].taxDtlval2 = ((GlobalVariables.dtlReturn[i].totalPrice -
          (GlobalVariables.dtlReturn[i].totalPrice *
              GlobalVariables.dtlReturn[i].discPDtl /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl) *
              GlobalVariables.dtlReturn[i].discPDtl2 /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl2 -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl /
                      100) +
                  GlobalVariables.dtlReturn[i].totAddDtl) *
                  GlobalVariables.dtlReturn[i].discPDtl2 /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl2) *
              GlobalVariables.dtlReturn[i].discPDtl3 /
              100) -
          GlobalVariables.dtlReturn[i].discvDtl -
          GlobalVariables.dtlReturn[i].totDiscDtl +
          GlobalVariables.dtlReturn[i].totAddDtl3) *
          (GlobalVariables.dtlReturn[i].taxDtl2 / 100));

      GlobalVariables.dtlReturn[i].taxDtlval3 =
      ((((GlobalVariables.dtlReturn[i].totalPrice -
          (GlobalVariables.dtlReturn[i].totalPrice *
              GlobalVariables.dtlReturn[i].discPDtl /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl / 100) +
              GlobalVariables.dtlReturn[i].totAddDtl) *
              GlobalVariables.dtlReturn[i].discPDtl2 /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl2 -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl / 100) +
              GlobalVariables.dtlReturn[i].totAddDtl -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl) *
                  GlobalVariables.dtlReturn[i].discPDtl2 / 100) +
              GlobalVariables.dtlReturn[i].totAddDtl2) *
              GlobalVariables.dtlReturn[i].discPDtl3 /
              100) -
          GlobalVariables.dtlReturn[i].discvDtl -
          GlobalVariables.dtlReturn[i].totDiscDtl +
          GlobalVariables.dtlReturn[i].totAddDtl3) +
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl / 100) +
              GlobalVariables.dtlReturn[i].totAddDtl -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl) +
                  GlobalVariables.dtlReturn[i].discPDtl2 / 100) +
              GlobalVariables.dtlReturn[i].totAddDtl2 -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl -
                  ((GlobalVariables.dtlReturn[i].totalPrice -
                      (GlobalVariables.dtlReturn[i].totalPrice *
                          GlobalVariables.dtlReturn[i].discPDtl / 100) +
                      GlobalVariables.dtlReturn[i].totAddDtl) *
                      GlobalVariables.dtlReturn[i].discPDtl2 / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl2) *
                  GlobalVariables.dtlReturn[i].discPDtl3 / 100) -
              GlobalVariables.dtlReturn[i].discvDtl -
              GlobalVariables.dtlReturn[i].totDiscDtl +
              GlobalVariables.dtlReturn[i].totAddDtl3) *
              (GlobalVariables.dtlReturn[i].taxDtl1 / 100))) +
          (((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl) *
                  GlobalVariables.dtlReturn[i].discPDtl2 /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl2 -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl -
                  ((GlobalVariables.dtlReturn[i].totalPrice -
                      (GlobalVariables.dtlReturn[i].totalPrice *
                          GlobalVariables.dtlReturn[i].discPDtl / 100) +
                      GlobalVariables.dtlReturn[i].totAddDtl) *
                      GlobalVariables.dtlReturn[i].discPDtl2 / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl2) *
                  GlobalVariables.dtlReturn[i].discPDtl3 /
                  100) -
              GlobalVariables.dtlReturn[i].discvDtl -
              GlobalVariables.dtlReturn[i].totDiscDtl +
              GlobalVariables.dtlReturn[i].totAddDtl3) +
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl -
                  ((GlobalVariables.dtlReturn[i].totalPrice -
                      (GlobalVariables.dtlReturn[i].totalPrice *
                          GlobalVariables.dtlReturn[i].discPDtl / 100) +
                      GlobalVariables.dtlReturn[i].totAddDtl) *
                      GlobalVariables.dtlReturn[i].discPDtl2 / 100) +
                  GlobalVariables.dtlReturn[i].totAddDtl2 -
                  ((GlobalVariables.dtlReturn[i].totalPrice -
                      (GlobalVariables.dtlReturn[i].totalPrice *
                          GlobalVariables.dtlReturn[i].discPDtl / 100) +
                      GlobalVariables.dtlReturn[i].totAddDtl -
                      ((GlobalVariables.dtlReturn[i].totalPrice -
                          (GlobalVariables.dtlReturn[i].totalPrice *
                              GlobalVariables.dtlReturn[i].discPDtl / 100) +
                          GlobalVariables.dtlReturn[i].totAddDtl) *
                          GlobalVariables.dtlReturn[i].discPDtl2 / 100) +
                      GlobalVariables.dtlReturn[i].totAddDtl2) *
                      GlobalVariables.dtlReturn[i].discPDtl3 / 100) -
                  GlobalVariables.dtlReturn[i].discvDtl -
                  GlobalVariables.dtlReturn[i].totDiscDtl +
                  GlobalVariables.dtlReturn[i].totAddDtl3) *
                  (GlobalVariables.dtlReturn[i].taxDtl1 / 100))))) *
          (GlobalVariables.dtlReturn[i].taxDtl3 / 100));

      GlobalVariables.dtlReturn[i].netPrice = GlobalVariables.dtlReturn[i].totalPrice -
          (GlobalVariables.dtlReturn[i].totalPrice *
              GlobalVariables.dtlReturn[i].discPDtl /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl) *
              GlobalVariables.dtlReturn[i].discPDtl2 /
              100) +
          GlobalVariables.dtlReturn[i].totAddDtl2 -
          ((GlobalVariables.dtlReturn[i].totalPrice -
              (GlobalVariables.dtlReturn[i].totalPrice *
                  GlobalVariables.dtlReturn[i].discPDtl /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl -
              ((GlobalVariables.dtlReturn[i].totalPrice -
                  (GlobalVariables.dtlReturn[i].totalPrice *
                      GlobalVariables.dtlReturn[i].discPDtl /
                      100) +
                  GlobalVariables.dtlReturn[i].totAddDtl) *
                  GlobalVariables.dtlReturn[i].discPDtl2 /
                  100) +
              GlobalVariables.dtlReturn[i].totAddDtl2) *
              GlobalVariables.dtlReturn[i].discPDtl3 /
              100) -
          GlobalVariables.dtlReturn[i].discvDtl -
          //  GlobalVariables.dtlReturn[i].totDiscDtl +
          GlobalVariables.dtlReturn[i].totAddDtl3 +
          GlobalVariables.dtlReturn[i].taxDtlval1 -
          GlobalVariables.dtlReturn[i].taxDtlval2 +
          GlobalVariables.dtlReturn[i].taxDtlval3;

      netTot += GlobalVariables.dtlReturn[i].totalPrice;
      setState(() {

      });
    }
    double totItemDisc = 0;
    for (var i = 0; i < GlobalVariables.dtlReturn.length; i++) {
      GlobalVariables.dtlReturn[i].totDiscDtl =
          ((GlobalVariables.dtlReturn[i].discPDtl * GlobalVariables.dtlReturn[i].totalPrice) / 100) +
              GlobalVariables.dtlReturn[i].discvDtl;
      totItemDisc += GlobalVariables.dtlReturn[i].totDiscDtl;
    }
    GlobalVariables.hdrReturn[0].totItemDisc = totItemDisc;
    if (GlobalVariables.hdrReturn.isEmpty) {
      GlobalVariables.hdrReturn.add(PosTblSalesModel(
          serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(4)));
    }
    GlobalVariables.hdrReturn[0].docTotal = netTot;
    GlobalVariables.hdrReturn[0].docNetPrice = (GlobalVariables.hdrReturn[0].discP != 0.0 || GlobalVariables.hdrReturn[0].discP == "" || GlobalVariables.hdrReturn[0].discP == null) ?
    (netTot - (netTot * GlobalVariables.hdrReturn[0].discP / 100)) - totItemDisc : ((netTot - (netTot * GlobalVariables.hdrReturn[0].discP / 100)) - totItemDisc - GlobalVariables.hdrReturn[0].discV);

    int x = GlobalVariables.hdrReturn[0].docNetPrice.toInt();
    int? y = int.tryParse(GlobalVariables.hdrReturn[0].docNetPrice
        .toStringAsFixed(2)
        .split('.')[1]) ??
        0;
    GlobalVariables.hdrReturn[0].tafqeet = tafqit.tafqitNumberWithParts(
        listOfNumberAndParts: [x, y],
        tafqitUnitCode: TafqitUnitCode.egyptianPound)!;
  }

  double calculateReturnNetPrice() {
    double netTot = 0.0;
    double totItemDisc = 0.0;

    for (var i = 0; i < GlobalVariables.dtlReturn.length; i++) {
      netTot += GlobalVariables.dtlReturn[i].totalPrice;
      // لو فيه خصومات على مستوى الصنف في المرتجع اضفها هنا بنفس الطريقة
      totItemDisc += GlobalVariables.dtlReturn[i].totDiscDtl;
    }

    double discP = GlobalVariables.hdrReturn[0].discP ?? 0.0;
    double discV = GlobalVariables.hdrReturn[0].discV ?? 0.0;

    double netPrice = (discP != 0.0)
        ? (netTot - (netTot * discP / 100)) - totItemDisc
        : (netTot - totItemDisc - discV);

    return netPrice;
  }

  double calculateReturnQuantity() {
    double totalQty = 0.0;

    for (var i = 0; i < GlobalVariables.dtlReturn.length; i++) {
      totalQty += GlobalVariables.dtlReturn[i].quantity;
    }

    return totalQty;
  }

  double calculateReturnTotal() {
    double total = 0.0;
    for (var i = 0; i < GlobalVariables.dtlReturn.length; i++) {
      total += GlobalVariables.dtlReturn[i].totalPrice;
    }
    return total;
  }


}
