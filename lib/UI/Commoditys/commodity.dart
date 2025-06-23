// import 'package:flutter/foundation.dart';
// ignore_for_file: body_might_complete_normally_catch_error, unused_local_variable, use_build_context_synchronously, file_names, non_constant_identifier_names, sized_box_for_whitespace, avoid_print, unnecessary_brace_in_string_interps, unnecessary_string_interpolations, empty_statements, unused_element, prefer_typing_uninitialized_variables, unnecessary_null_comparison

import 'dart:async';

// 'package:qrscan/qrscan.dart' as scanner;
import 'dart:io';

//import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

//import 'package:my_car_wash/screens/bluetooth_screen_3.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_prices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitem_units_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemprices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemstocks_model.dart';
import 'package:pediaPOS/Data/Models/dealersBalance_model.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';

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
import '../../Data/Models/SQLiteModels/pos_tblcommodity_dtl_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblcommodity_model.dart';
import '../../Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../Data/Models/SQLiteModels/sc_tblitems_model.dart';
import '../../Data/Models/Store.dart';
import '../../Data/Models/agent_model.dart';

// import '../../Data/Provider/user_provider.dart';
import '../../Globals/GlobalVariables.dart';
import '../../core/utils/shared_widgets/confirmation_dialog.dart';
import '../Pdf/New_GeneratePdf.dart';
import '../edit_sales/presentation/views/read_invoices_header_online.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({
    super.key,
  });

  @override
  OrderScreenState createState() => OrderScreenState();
}

enum PayKind { cash, agel, visa }

class OrderScreenState extends State<OrderScreen> {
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
      bool exists = GlobalVariables.dtlorder.any((item) => item.itemId == id);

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
    var x = await SQLiteDbProvider.db.getMaxCode(6);
    if (GlobalVariables.hdrorder.isEmpty) {
      PosTblCommodityModel hdr1 = PosTblCommodityModel(
          serialIdSqlite: x,
          agentId: agent.agentlID,
          userCreate: userID,
          createDate: DateTime.now().toString(),
          printCount: 0,
          serialID: 0,
          docDate: DateTime.now().toString(),
          docCase: 0,
          docOn: 0,
          docOnID: 0,
          refNo: x.toString());
      GlobalVariables.hdrorder.add(hdr1);
      setState(() {
        _payKind = PayKind.cash;
      });
    }
    controlerDealerName.text = GlobalVariables.hdrorder[0].dealerName;
  }

  late PosPricesModel? selectedPriceModel;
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
    int index = GlobalVariables.dtlorder.indexWhere((item) =>
    item.itemId == itemCheck.itemID);

    if (index != -1) {
      // If the item exists, increment its quantity
      setState(() {
        GlobalVariables.dtlorder[index].quantity += 1;
        calc();

      });
    } else {
      // If the item does not exist, add it to the list with quantity 1
      addItemToGrid(itemCheck);
    }
  }

  addItemOrIncrementQuantitybarcode(SCTblItemsModel itemCheck) {
    // Check if an item with the given ID exists in the list
    int index = GlobalVariables.dtlorder.indexWhere((item) =>
    item.itemId == itemCheck.itemID);

    if (index != -1) {
      // If the item exists, increment its quantity
      setState(() {
        GlobalVariables.dtlorder[index].quantity += 1;
        calc();


      });
    } else {
      // If the item does not exist, add it to the list with quantity 1

      // addItemToGrid(
      //       item[0], item_1[0].unitId, item_1[0].codeDtl, item_1[0].barcode);
    }
  }

  late List<PosPricesModel> pos_prices_data;
  SCTblItemUnitsModel? selectedUnitsModel;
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
            GlobalVariables.hdrorder.isEmpty ||
                (GlobalVariables.hdrorder.isNotEmpty &&
                    GlobalVariables.hdrorder[0].serialID == 0)
                ? "طلب بضاعه"
                : "تعديل فاتورة مبيعات رقم ${GlobalVariables.hdrorder[0]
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
            if (GlobalVariables.hdrorder.isEmpty ||
                (GlobalVariables.hdrorder.isNotEmpty &&
                    GlobalVariables.hdrorder[0].serialID == 0))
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
                      var userID = GlobalVariables.hdrorder[0].userCreate;
                      var agent = GlobalVariables.hdrorder[0].agentId;
                      var x = await SQLiteDbProvider.db.getMaxCode(6);
                      GlobalVariables.hdrorder.clear();
                      GlobalVariables.dtlorder.clear();
                      if (GlobalVariables.hdrorder.isEmpty) {
                        PosTblCommodityModel hdr1 = PosTblCommodityModel(
                          serialIdSqlite: x,
                          agentId: agent,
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
                        GlobalVariables.hdrorder.add(hdr1);
                      }
                      controlerDealerName.text =
                          GlobalVariables.hdrorder[0].dealerName;
                    });
                  }
                },
              ),
          ],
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
                                  .getItemByNameOrder(pattern);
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
                            GlobalVariables.hdrorder[0].dealerId ==  null || GlobalVariables.hdrorder[0].dealerId == 0 ?       ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('برجاء ادخال اسم المخزن اولا',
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
                            ) : ()async{
                              //   addItemOrIncrementQuantityManual(item);
                              int index = GlobalVariables.dtlorder.indexWhere((
                                  product) => product.itemId == item.itemID);

                              if (index != -1) {
                                // If the item exists, increment its quantity
                                setState(() {
                                  GlobalVariables.dtlorder[index].quantity += 1;
                                  calc();

                                });
                              } else {
                                // If the item does not exist, add it to the list with quantity 1
                                await addItemToGrid(item);
                              }
                              //     addItemToGrid(item);

                            }();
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
                        child: TypeAheadField<StoreModel>(
                          hideOnEmpty: true,
                          hideOnSelect: true,
                          hideWithKeyboard: true,
                          hideOnUnfocus: true,
                          controller: controlerDealerName,
                          suggestionsCallback: (pattern) async {
                            if (pattern.length > 1) {
                              int currentDefBransh = CacheHelper.getData(key: "Bransh") ?? 0;

                              List<StoreModel> allStores = await SQLiteDbProvider.db.getStoresByName(pattern);

                              // استبعاد المخازن التي تحتوي على نفس رقم DefBransh
                              return allStores.where((store) => store.storeID != currentDefBransh).toList();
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

                                      hintText: 'اسم المخزن',
                                      hintStyle: TextStyle(
                                          fontSize: 14, color: Colors.black54)
                                  )),
                            );
                          },
                          //   **************
                          itemBuilder: (context, dealer) {
                            final x = dealer;
                            return ListTile(
                              title: Text("${x.storeName}", style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontFamily: "alex"),),
                            );
                          },
                          onSelected: (dealer) async {
                            List<StoreModel> model =
                            await SQLiteDbProvider.db
                                .getStoresByName(dealer.storeID.toString());
                            setState(() {
                              print(
                                  "PriceSaleIdOfDealerSelected=$PriceSaleIdOfDealerSelected");

                              controlerDealerName.text = dealer.storeName;

                              FocusScope.of(context).unfocus();
                              GlobalVariables.hdrorder[0].dealerId = dealer.storeID;
                              GlobalVariables.hdrorder[0].dealerIDSqlite =
                                  dealer.storeID;
                              GlobalVariables.hdrorder[0].dealerName =
                                  dealer.storeName;
                              print('//////////${GlobalVariables.hdrorder[0].dealerId}///////');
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
                      itemCount: GlobalVariables.dtlorder.length),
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
                //                             GlobalVariables.hdrorder.isNotEmpty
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
                //                             GlobalVariables.hdrorder.isNotEmpty
                //                                 ? GlobalVariables.hdrorder[0].qnt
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
                //           GlobalVariables.hdrorder.isNotEmpty
                //               ? GlobalVariables.hdrorder[0].tafqeet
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
                      Text(textDirection: TextDirection.rtl,
                        GlobalVariables.hdrorder.isNotEmpty
                            ? GlobalVariables.hdrorder[0].qnt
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
                      Text(
                        textDirection: TextDirection.rtl,
                        GlobalVariables.hdrorder.isNotEmpty
                            ? GlobalVariables
                            .hdrorder[0].docNetPrice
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
              //           GlobalVariables.hdrorder.isNotEmpty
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
      int index = GlobalVariables.dtlorder.indexWhere((item) =>
      item.itemId == item2[0].itemID);

      if (index != -1) {
        // If the item exists, increment its quantity
        setState(() {
          GlobalVariables.dtlorder[index].quantity += 1;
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
          .getAllItemDataByIDOrder(item.itemID, 0,
          PriceSaleIdOfDealerSelected, barcodeUnitID);
      print(fillSearch[0].toString());
      late double model;
      late num stockChange;

      try{

        model  = await SQLiteDbProvider.db
            .fillSCTblItemStocksOrderById(GlobalVariables.hdrorder[0].dealerId!, fillSearch[0].itemID);
      }catch(e){

        model = 0;
      }
      //////////////////////////////////
      // if (CacheHelper.getData(key: "ConnectionMode") == true) {
      //   model = await SQLiteDbProvider.db
      //       .fillSCTblItemStocksById(agent.branchID, fillSearch[0].itemID);
      // }

      print(CacheHelper.getData(key: "ConnectionMode"));
      //print(model.toString());
      //////////////////here wherw ////////////////////
// Future <num>change()async{
//    if( CacheHelper.getData(key: "ConnectionMode")) {
//       model= await SQLiteDbProvider.db.fillSCTblItemStocksById(agent.branchID,GlobalVariables.dtlorder[index].itemId);
//       stockChange=  model[0].currentStock;
//       print(stockChange);
//    // print(model[0].currentStock);

//     }
//     return stockChange;

//CacheHelper.getData(key: "ConnectionMode") ?model[0].currentStock  :
      print(CacheHelper.getData(key: "ConnectionMode"));


      // var x=GlobalVariables.dtlorder.firstWhere((element) => element.itemId==item.itemID);
      PosTblCommodityDtlModel dtl1 = PosTblCommodityDtlModel(
          recId: GlobalVariables.dtlorder.length + 1,
          serialId: GlobalVariables.hdrorder[0].serialID ?? 0,
          serialIdSqlite: GlobalVariables.hdrorder[0].serialIdSqlite,
          codeDtl: codeDtl == "" ? getCodeDtl(item.itemID.toString()) : codeDtl,
          branchIdDtl: agent.branchID,
          barCode: barcode,
          itemId: item.itemID,
          quantity: qty,
          stockQuantity: model,
          unitId: item.devSalUnit,
          convParm: fillSearch[0].convParm,
          itemCost: item.lastCost,
          itemPrice: fillSearch[0].itemPrice1,
          totalCost: fillSearch[0].itemPrice,
          discPDtl: 0,
          discvDtl: 0,
          totDiscDtl: 0,
          totAddDtl: 0,
          netPrice: fillSearch[0].itemPrice1,
          invDistDisc: 0,
          invDistTotDisc: 0,
          invDistTotAdd: 0,
          salesDtlNote: "",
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
        GlobalVariables.dtlorder.add(dtl1);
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
                  Text(GlobalVariables.dtlorder[index].netPrice.toStringAsFixed(2),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "alex",
                        fontWeight: FontWeight.w400,
                        fontSize: 15),)),
            ),
            Expanded(
              flex: 12,
              child: getGesture(
                  index,
                  Text(GlobalVariables.dtlorder[index].quantity.toStringAsFixed(2),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "alex",
                        fontWeight: FontWeight.w400,
                        fontSize: 15),)),
            ),
            Expanded(
              flex: 20,
              child: getGesture(
                  index,
                  Text(GlobalVariables.dtlorder[index].itemPrice.toStringAsFixed(2),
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
                    GlobalVariables.dtlorder[index].itemName,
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
    if (GlobalVariables.hdrorder[0].serialID != 0) {
      showExitDialog(context, onPressedNo: () {
        Navigator.of(context).pop();
      }, onPressedYes: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
        GlobalVariables.hdrorder = [];
        GlobalVariables.dtlorder = [];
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
            GlobalVariables.dtlorder[index].itemPrice.toString();
        controlerQuantity.text = GlobalVariables.dtlorder[index].quantity.toString();
        controlerTotalPrice.text =
            GlobalVariables.dtlorder[index].totalPrice.toString();
        controlerDiscVal.text = GlobalVariables.dtlorder[index].discvDtl.toString();
        controlerDiscPer.text = GlobalVariables.dtlorder[index].discPDtl.toString();
        controlerNote.text = GlobalVariables.dtlorder[index].salesDtlNote.toString();
        pos_Units_data = await SQLiteDbProvider.db.getItemUnitsData(GlobalVariables.dtlorder[index].itemId);

        // print("index: $index, header order list: ${GlobalVariables.hdrorder.toString()},${GlobalVariables.hdrorder[index].dealerId}");
        setState(() {

          GlobalVariables.dtlorder[index].stockQuantity.toString();
        });

        showDialog(
          context: context,
          builder: (BuildContext context) =>
              itemDtlDialog(context, index, GlobalVariables.dtlorder[index].itemPrice.toInt()),
        );
      },
      child: x,
    );
  }

  Widget getGestureHdr(Widget x) {
    return GestureDetector(
      onTap: () async {
        if (GlobalVariables.hdrorder.isEmpty) {
          PosTblCommodityModel hdr1 = PosTblCommodityModel(
              serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(6));
          GlobalVariables.hdrorder.add(hdr1);
        }
        PosTblCommodityModel hdr = GlobalVariables.hdrorder[0];
        controlerTotal.text = hdr.docTotal.toString();
        controlerDisc.text = hdr.discP.toString();
        controlerDealerName.text = hdr.dealerName;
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
                                          Container(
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
                                                  GlobalVariables.hdrorder[0]
                                                      .docTotal
                                                      .toString())),
                                        ],
                                      ),
                                    ),
                                  ),

                                  SizedBox(

                                      child: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment
                                              .end,
                                          children: [

                                          ],
                                        ),
                                      )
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
                                                      .hdr[0].monyCash =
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
                                                  (GlobalVariables.hdrorder[0]
                                                      .docNetPrice -
                                                      GlobalVariables
                                                          .hdr[0]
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
                                    height: 10.0,
                                  ),
                                  Row(children: [
                                    Expanded(
                                      child: TypeAheadField<StoreModel>(
                                        hideOnEmpty: true,
                                        hideOnSelect: true,
                                        hideWithKeyboard: true,
                                        hideOnUnfocus: true,
                                        controller: controlerDealerName,
                                        suggestionsCallback: (pattern) async {
                                          if (pattern.length > 1) {
                                            int currentDefBransh = CacheHelper.getData(key: "Bransh") ?? 0;

                                            List<StoreModel> allStores = await SQLiteDbProvider.db.getStoresByName(pattern);

                                            // استبعاد المخازن التي تحتوي على نفس رقم DefBransh
                                            return allStores.where((store) => store.storeID != currentDefBransh).toList();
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
                                                  Text('اسم المخزن',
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
                                            title: Text(x.storeName),
                                          );
                                        },
                                        onSelected: (dealer) async {
                                          setState(() {
                                            controlerDealerName.text =
                                                dealer.storeName;
                                            FocusScope.of(context).unfocus();
                                            GlobalVariables.hdrorder[0].dealerId =
                                                dealer.storeID;

                                            GlobalVariables.hdrorder[0]
                                                .dealerIDSqlite =
                                                dealer.storeID;
                                            GlobalVariables.hdrorder[0].dealerName =
                                                dealer.storeName;
                                            print(GlobalVariables.hdrorder[0].dealerId);

                                          });
                                        },
                                      ),
                                    ),
                                  ]),

                                  SizedBox(
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        textDirection: TextDirection.rtl,
                                        children: [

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
                                  backgroundColor: Color(0xff5D8AA8),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5)
                                  )
                              ),
                              onPressed: () async {

                                if (GlobalVariables.hdrorder.isNotEmpty &&
                                    GlobalVariables.dtlorder.isNotEmpty ) {
                                  double invoiceAmount = double.parse(controlerTotal.text);

                                  int dealerId = GlobalVariables.hdrorder[0].dealerId ?? 0; // استخدام 0 كقيمة افتراضية

                                  List<DealersBalanceModel> dealerBalance = await SQLiteDbProvider.db
                                      .getDealersBalanceByDealerId(dealerId);
                                  List<PosTblDealersModel> dealerData = await SQLiteDbProvider.db
                                      .getDealerById(dealerId.toString());


                                  double currentBalance =0.0;
                                  double creditLimit =0.0;
                                  bool allowCredit=true;
                                  if  (dealerBalance.length>0) {
                                    currentBalance= dealerBalance[0].balance;


                                    creditLimit= dealerBalance[0].creditLimit;
                                    allowCredit=dealerData[0].allowCredit = false;
                                    print('/////${dealerData[0]
                                        .allowCredit}/////////');
                                  }

                                  setState(() {
                                    GlobalVariables.hdrorder[0].docTotal =
                                        double.parse(controlerTotal.text);
                                    GlobalVariables.hdrorder[0].discP =
                                        double.parse(controlerDisc.text);

                                    GlobalVariables.hdrorder[0].note =
                                        controlerHdrNote.text;
                                    calc();


                                  });


                                  /*await SQLiteDbProvider.db
                                      .updateListProducts(
                                      GlobalVariables.dtlorder);*/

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
                                  if ((result == true && checker_Connection_Mode == true) ||  (result == true)) {
                                    print(
                                        "checker_Connection_Mode_Value=====$checker_Connection_Mode");
                                    print("Value Of Result = $result");
                                    print("========DeforeDone-====");

                                    try {
                                      var response;
                                      if (GlobalVariables.hdrorder[0].serialID ==
                                          0) {
                                        print('salesInsert');
                                        response = await Api.orderInsert(
                                            GlobalVariables.hdrorder,
                                            GlobalVariables.dtlorder);

                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('تم اضافة الفاتورة'),
                                            backgroundColor: Colors.green,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius
                                                    .circular(10)),
                                            duration: Duration(seconds: 3),
                                          ),
                                        );


                                      } else {
                                        print('sales update online');
                                        Navigator.of(context).pop();

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('تم تعديل الفاتورة'),
                                            backgroundColor: Colors.green,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius
                                                    .circular(10)),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                      if (response[0]["Result"] == "O.K") {

                                        // int? result = await SQLiteDbProvider.db
                                        //     .saveSalesInv(
                                        //     hdr: GlobalVariables.hdrorder[0],
                                        //     dtl: GlobalVariables.dtlorderorder);
                                        // await SQLiteDbProvider.db
                                        //     .updateListProducts(
                                        //     GlobalVariables.dtlorder);

                                        //   dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrorder[0].dealerId.toString());
                                        //   if(dealerNum[0] !=0){

                                        // dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrorder[0].dealerId.toString());
                                        //  print(dealerNum[0].mobile);

                                        // } else if (dealerNum == 0){

                                        // dealerNum= await SQLiteDbProvider.db.getDealerSqliteDealerid (GlobalVariables.hdrorder[0].dealerIDSqlite.toString());
                                        // print(dealerNum[0].mobile);

                                        // }
                                        print(
                                            " Result ============== ${result}");

                                        List<PosTblDealersModel> dealerNum;
                                        if (GlobalVariables.hdrorder[0].dealerId ==
                                            0) {
                                          dealerNum = await SQLiteDbProvider.db
                                              .getDealerByIDSqlite(
                                              GlobalVariables
                                                  .hdrorder[0].dealerIDSqlite
                                                  .toString());
                                        } else {
                                          dealerNum = await SQLiteDbProvider.db
                                              .getDealerById(GlobalVariables
                                              .hdrorder[0].dealerId
                                              .toString());
                                        }


                                      }
                                    } catch (e) {
                                      Navigator.of(context).pop();
                                      print(e);
                                    }

                                    Navigator.of(context, rootNavigator: true).pop();


                                  }

                                  else if(result != true ){
                                    Navigator.of(context).pop();
                                    AwesomeDialog(
                                      context: context,
                                      width: double.infinity,
                                      dialogType: DialogType.success,
                                      animType: AnimType.rightSlide,
                                      btnCancelColor: const Color(0xffBF4F51),
                                      btnOkColor: const Color(0xff5D8AA8),
                                      body: Padding(
                                        padding: EdgeInsets.only(top: 25,right: 5),
                                        child: Text(
                                          'عميلنا العزيز تحقق من الاتصال بالانترنت',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: "alex",
                                              color: Color.fromARGB(255, 83, 82, 82)),
                                        ),
                                      ),
                                      title: '',
                                      btnOk: TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        style: TextButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(5)),
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 8, horizontal: 16),
                                          backgroundColor: Color(0xff00957b),
                                        ),
                                        child: Text(
                                          "OK",
                                          style: TextStyle(
                                              fontSize: 15.5,
                                              fontFamily: "alex",
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      desc: '',
                                      btnOkOnPress: () {},
                                    ).show();

                                  }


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
  var controlerPaid = TextEditingController();
  var controlerRest = TextEditingController();
  var controlerHdrNote = TextEditingController();
  var controlerPriceId = TextEditingController();

  Widget itemDtlDialog(BuildContext context, int index, int priceID) {
    bool ischange = false;
    late List<SCTblItemPricesModel> x;
    late List<SCTblItemStocksModel> model;
    late num stockChange;
//   model = await SQLiteDbProvider.db.fillSCTblItemStocksById( agent.branchID,GlobalVariables.dtlorder[index].itemId);
//    print(model.toString());
// Future <num>change()async{
//    if( CacheHelper.getData(key: "ConnectionMode")) {
//       model= await SQLiteDbProvider.db.fillSCTblItemStocksById(agent.branchID,GlobalVariables.dtlorder[index].itemId);
//       stockChange=  model[0].currentStock;
//       print(stockChange);
//    // print(model[0].currentStock);

//     }
//     return stockChange;

// }

    for (PosPricesModel model in pos_prices_data) {
      if (model.priceId == priceID) {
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
              GlobalVariables.dtlorder[index].itemName,
              style: TextStyle(fontSize: 15, fontFamily: "alex"),
              textAlign: TextAlign.center,),
            content: SingleChildScrollView(
              child: Column(
                textDirection: TextDirection.rtl,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: 20,),
                  // const Text(
                  //   "خطة التسعير",
                  //   style: TextStyle(fontSize: 13.5, fontFamily: "alex"),
                  // ),
                  SizedBox(height: 5,),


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
                          //       GlobalVariables.dtl[index].unitName,
                          //       style: TextStyle(
                          //           fontFamily: "alex", fontSize: 13),)),
                          DropdownButtonFormField<SCTblItemUnitsModel>(
                            value: selectedUnitsModel ?? pos_Units_data.first,
                            onChanged: (SCTblItemUnitsModel? newValue) async {
                              setState(() {
                                selectedUnitsModel = newValue;
                                //  print("value ${GlobalVariables.dtl[index].itemId}");

                                GlobalVariables.dtlorder[index].unitId = newValue!.unitId;


                              });
                              x = await SQLiteDbProvider.db.getItemPriceByUnitId(
                                  selectedPriceModel!.priceId,
                                  GlobalVariables.dtlorder[index].itemId,newValue!.recId);
                              setState(() {
                                if(newValue.recId == 1){
                                  GlobalVariables.dtlorder[index].itemPrice = x[0].itemPrice1;
                                  controlerItemPrice.text = x[0].itemPrice1.toString();
                                }
                                else if(newValue.recId == 2){
                                  GlobalVariables.dtlorder[index].itemPrice = x[0].itemPrice2;
                                  controlerItemPrice.text = x[0].itemPrice2.toString();
                                }
                                else if(newValue.recId == 3){
                                  GlobalVariables.dtlorder[index].itemPrice = x[0].itemPrice3;
                                  controlerItemPrice.text = x[0].itemPrice3.toString();
                                }
                                GlobalVariables.dtlorder[index].convParm = newValue.convParm;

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
                              readOnly: true,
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
                                  GlobalVariables.dtlorder[index].itemPrice =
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
                                      GlobalVariables.dtlorder[index].quantity =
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
                                readOnly: true,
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
                                    GlobalVariables.dtlorder[index].discvDtl =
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
                              readOnly: true,
                              showCursor: false,
                              keyboardType: TextInputType.number,
                              onTap: () =>
                              controlerDiscPer.selection = TextSelection(
                                  baseOffset: 0,
                                  extentOffset: controlerDiscPer.value.text
                                      .length),
                              onChanged: (text) {
                                setState(() {
                                  GlobalVariables.dtlorder[index].discPDtl =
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
                            readOnly: true,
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
                                  GlobalVariables.dtlorder[index].stockQuantity
                                      .toString()
                              )),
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
                    setState(() {
                      GlobalVariables.dtlorder.removeAt(index);
                      calc();


                    });

                    Navigator.of(context).pop();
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
                  // لو الكمية أكبر من الرصيد
                  if (GlobalVariables.dtlorder[index].quantity > GlobalVariables.dtlorder[index].stockQuantity) {
                    AwesomeDialog(
                      context: context,
                      width: double.infinity,
                      dialogType: DialogType.error, // خليه error عشان تنبيه
                      animType: AnimType.rightSlide,
                      btnOkColor: const Color(0xff5D8AA8),
                      body: Padding(
                        padding: EdgeInsets.only(top: 25),
                        child: Text(
                          'عميلنا العزيز، الكمية المطلوبة أكبر من الرصيد الموجود في المخزن.\nبرجاء تقليل الكمية.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 15,
                              fontFamily: "alex",
                              color: Color.fromARGB(255, 83, 82, 82)),
                        ),
                      ),
                      title: '',
                      btnOk: TextButton(
                        onPressed: () {
                          setState(() {
                            GlobalVariables.dtlorder[index].quantity = 1;
                            controlerQuantity.text = '1';
                          });
                          Navigator.of(context).pop(); // يقفل الديالوج
                        },
                        style: TextButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          backgroundColor: Color(0xff00957b),
                        ),
                        child: Text(
                          "موافق",
                          style: TextStyle(
                              fontSize: 15.5,
                              fontFamily: "alex",
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                      desc: '',
                    ).show();

                    return; // عشان ميكملش تنفيذ الكود بعد كده
                  }
                  x = await SQLiteDbProvider.db.getItemPriceByPriceId(
                      selectedPriceModel!.priceId,
                      GlobalVariables.dtlorder[index].itemId);
                  setState(() {

                      GlobalVariables.dtlorder[index].itemPrice =
                          double.parse(controlerItemPrice.text);


                    // Updating PayKind in one place
                    if (_payKind == PayKind.cash) {
                      _payKind = PayKind.cash;

                    } else if (_payKind == PayKind.agel) {
                      _payKind = PayKind.agel;

                    } else {
                      _payKind = PayKind.visa;

                    }
                  });


                  await calc();

                  setState(() {});

                  // Close the dialog
                  Navigator.of(context).pop();

                  print(GlobalVariables.hdrorder[0].docNetPrice);
                }
                ,
                child: const Text('متابعة', style: TextStyle(
                    fontSize: 13.5, fontFamily: "alex", color: Colors.white),),
              ),
            ],
          ),
    );
  }

  double netTot = 0;
  Future<void> calc() async {
    GlobalVariables.hdrorder[0].qnt = 0;
    netTot = 0;
    for (var i = 0; i < GlobalVariables.dtlorder.length; i++) {
      GlobalVariables.dtlorder[i].recId = i + 1;
      GlobalVariables.hdrorder[0].qnt += GlobalVariables.dtlorder[i].quantity;
      GlobalVariables.dtlorder[i].totalCost = GlobalVariables.dtlorder[i].itemCost *
          GlobalVariables.dtlorder[i].quantity *
          GlobalVariables.dtlorder[i].convParm;
      GlobalVariables.dtlorder[i].totalPrice =
          GlobalVariables.dtlorder[i].itemPrice * GlobalVariables.dtlorder[i].quantity;
      GlobalVariables.dtlorder[i].taxDtlval1 = ((GlobalVariables.dtlorder[i].totalPrice -
          (GlobalVariables.dtlorder[i].totalPrice *
              GlobalVariables.dtlorder[i].discPDtl /
              100) +
          GlobalVariables.dtlorder[i].totAddDtl -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl /
                  100) +
              GlobalVariables.dtlorder[i].totAddDtl) *
              0 /
              100) +
          0 -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl /
                  100) +
              GlobalVariables.dtlorder[i].totAddDtl -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl /
                      100) +
                  GlobalVariables.dtlorder[i].totAddDtl) *
                  0 /
                  100) +
              0) *
              0 /
              100) -
          GlobalVariables.dtlorder[i].discvDtl -
          GlobalVariables.dtlorder[i].totDiscDtl +
          0) *
          (GlobalVariables.dtlorder[i].taxDtl1 / 100));

      GlobalVariables.dtlorder[i].taxDtlval2 = ((GlobalVariables.dtlorder[i].totalPrice -
          (GlobalVariables.dtlorder[i].totalPrice *
              GlobalVariables.dtlorder[i].discPDtl /
              100) +
          GlobalVariables.dtlorder[i].totAddDtl -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl /
                  100) +
              GlobalVariables.dtlorder[i].totAddDtl) *
              0 /
              100) +
          0 -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl /
                  100) +
              GlobalVariables.dtlorder[i].totAddDtl -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl /
                      100) +
                  GlobalVariables.dtlorder[i].totAddDtl) *
                  0 /
                  100) +
              0) *
              0 /
              100) -
          GlobalVariables.dtlorder[i].discvDtl -
          GlobalVariables.dtlorder[i].totDiscDtl +
          0) *
          (GlobalVariables.dtlorder[i].taxDtl2 / 100));

      GlobalVariables.dtlorder[i].taxDtlval3 =
      ((((GlobalVariables.dtlorder[i].totalPrice -
          (GlobalVariables.dtlorder[i].totalPrice *
              GlobalVariables.dtlorder[i].discPDtl /
              100) +
          GlobalVariables.dtlorder[i].totAddDtl -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl / 100) +
              GlobalVariables.dtlorder[i].totAddDtl) *
              0 /
              100) +
          0 -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl / 100) +
              GlobalVariables.dtlorder[i].totAddDtl -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl / 100) +
                  GlobalVariables.dtlorder[i].totAddDtl) *
                  0 / 100) +
              0) *
              0 /
              100) -
          GlobalVariables.dtlorder[i].discvDtl -
          GlobalVariables.dtlorder[i].totDiscDtl +
          0) +
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl / 100) +
              GlobalVariables.dtlorder[i].totAddDtl -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl / 100) +
                  GlobalVariables.dtlorder[i].totAddDtl) +
                  0 / 100) +
              0 -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl / 100) +
                  GlobalVariables.dtlorder[i].totAddDtl -
                  ((GlobalVariables.dtlorder[i].totalPrice -
                      (GlobalVariables.dtlorder[i].totalPrice *
                          GlobalVariables.dtlorder[i].discPDtl / 100) +
                      GlobalVariables.dtlorder[i].totAddDtl) *
                      0 / 100) +
                  0) *
                  0 / 100) -
              GlobalVariables.dtlorder[i].discvDtl -
              GlobalVariables.dtlorder[i].totDiscDtl +
              0) *
              (GlobalVariables.dtlorder[i].taxDtl1 / 100))) +
          (((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl /
                  100) +
              GlobalVariables.dtlorder[i].totAddDtl -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl / 100) +
                  GlobalVariables.dtlorder[i].totAddDtl) *
                  0 /
                  100) +
              0 -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl / 100) +
                  GlobalVariables.dtlorder[i].totAddDtl -
                  ((GlobalVariables.dtlorder[i].totalPrice -
                      (GlobalVariables.dtlorder[i].totalPrice *
                          GlobalVariables.dtlorder[i].discPDtl / 100) +
                      GlobalVariables.dtlorder[i].totAddDtl) *
                      0 / 100) +
                  0) *
                  0 /
                  100) -
              GlobalVariables.dtlorder[i].discvDtl -
              GlobalVariables.dtlorder[i].totDiscDtl +
              0) +
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl / 100) +
                  GlobalVariables.dtlorder[i].totAddDtl -
                  ((GlobalVariables.dtlorder[i].totalPrice -
                      (GlobalVariables.dtlorder[i].totalPrice *
                          GlobalVariables.dtlorder[i].discPDtl / 100) +
                      GlobalVariables.dtlorder[i].totAddDtl) *
                      0 / 100) +
                  0 -
                  ((GlobalVariables.dtlorder[i].totalPrice -
                      (GlobalVariables.dtlorder[i].totalPrice *
                          GlobalVariables.dtlorder[i].discPDtl / 100) +
                      GlobalVariables.dtlorder[i].totAddDtl -
                      ((GlobalVariables.dtlorder[i].totalPrice -
                          (GlobalVariables.dtlorder[i].totalPrice *
                              GlobalVariables.dtlorder[i].discPDtl / 100) +
                          GlobalVariables.dtlorder[i].totAddDtl) *
                          0 / 100) +
                      0) *
                      0 / 100) -
                  GlobalVariables.dtlorder[i].discvDtl -
                  GlobalVariables.dtlorder[i].totDiscDtl +
                  0) *
                  (GlobalVariables.dtlorder[i].taxDtl1 / 100))))) *
          (GlobalVariables.dtlorder[i].taxDtl3 / 100));

      GlobalVariables.dtlorder[i].netPrice = GlobalVariables.dtlorder[i].totalPrice -
          (GlobalVariables.dtlorder[i].totalPrice *
              GlobalVariables.dtlorder[i].discPDtl /
              100) +
          GlobalVariables.dtlorder[i].totAddDtl -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl /
                  100) +
              GlobalVariables.dtlorder[i].totAddDtl) *
              0 /
              100) +
          0 -
          ((GlobalVariables.dtlorder[i].totalPrice -
              (GlobalVariables.dtlorder[i].totalPrice *
                  GlobalVariables.dtlorder[i].discPDtl /
                  100) +
              GlobalVariables.dtlorder[i].totAddDtl -
              ((GlobalVariables.dtlorder[i].totalPrice -
                  (GlobalVariables.dtlorder[i].totalPrice *
                      GlobalVariables.dtlorder[i].discPDtl /
                      100) +
                  GlobalVariables.dtlorder[i].totAddDtl) *
                  0 /
                  100) +
              0) *
              0 /
              100) -
          GlobalVariables.dtlorder[i].discvDtl -
          //  GlobalVariables.dtlorder[i].totDiscDtl +
          0 +
          GlobalVariables.dtlorder[i].taxDtlval1 -
          GlobalVariables.dtlorder[i].taxDtlval2 +
          GlobalVariables.dtlorder[i].taxDtlval3;

      netTot += GlobalVariables.dtlorder[i].totalPrice;
      setState(() {

      });
    }
    double totItemDisc = 0;
    for (var i = 0; i < GlobalVariables.dtlorder.length; i++) {
      GlobalVariables.dtlorder[i].totDiscDtl =
          ((GlobalVariables.dtlorder[i].discPDtl * netTot) / 100) +
              GlobalVariables.dtlorder[i].discvDtl;
      totItemDisc += GlobalVariables.dtlorder[i].totDiscDtl;
    }
    GlobalVariables.hdrorder[0].totItemDisc = totItemDisc;
    if (GlobalVariables.hdrorder.isEmpty) {
      GlobalVariables.hdrorder.add(PosTblCommodityModel(
          serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(6)));
    }
    GlobalVariables.hdrorder[0].docTotal = netTot;
    GlobalVariables.hdrorder[0].docNetPrice = (GlobalVariables.hdrorder[0].discP != 0.0 || GlobalVariables.hdrorder[0].discP == "" || GlobalVariables.hdrorder[0].discP == null) ?
    (netTot - (netTot * GlobalVariables.hdrorder[0].discP / 100)) - totItemDisc : ((netTot - (netTot * GlobalVariables.hdrorder[0].discP / 100)) - totItemDisc - GlobalVariables.hdrorder[0].discV);

    int x = GlobalVariables.hdrorder[0].docNetPrice.toInt();
    int? y = int.tryParse(GlobalVariables.hdrorder[0].docNetPrice
        .toStringAsFixed(2)
        .split('.')[1]) ??
        0;
    GlobalVariables.hdrorder[0].tafqeet = tafqit.tafqitNumberWithParts(
        listOfNumberAndParts: [x, y],
        tafqitUnitCode: TafqitUnitCode.egyptianPound)!;
  }

}