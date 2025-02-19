// import 'package:flutter/foundation.dart';
// ignore_for_file: body_might_complete_normally_catch_error, unused_local_variable, use_build_context_synchronously, file_names, non_constant_identifier_names, sized_box_for_whitespace, avoid_print, unnecessary_brace_in_string_interps, unnecessary_string_interpolations, empty_statements, unused_element, prefer_typing_uninitialized_variables

import 'dart:async';
//import 'package:qrscan/qrscan.dart' as scanner;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_prices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemprices_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitemstocks_model.dart';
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

import '../../Data/API_Methods/Sales_data.dart';
import '../../Data/Models/SQLiteModels/fill_search_model.dart';
import '../../Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../Data/Models/SQLiteModels/sc_tblitems_model.dart';
import '../../Data/Models/agent_model.dart';
// import '../../Data/Provider/user_provider.dart';
import '../../Globals/GlobalVariables.dart';
import '../Pdf/New_GeneratePdf.dart';

class priceOrderPage extends StatefulWidget {
  const priceOrderPage({
    super.key,
  });
  @override
  priceOrderPageState createState() => priceOrderPageState();
}

enum PayKind { cash, agel, visa }

class priceOrderPageState extends State<priceOrderPage> {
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
    if (GlobalVariables.defaultPriceId == 0) {
      GlobalVariables.defaultPriceId = pos_prices_data[0].priceId;
    }
    //  await SQLiteDbProvider.db.initializeBoxCash();
    print(pos_prices_data.toString());
    selectedPriceModel = pos_prices_data[0];
    getDropdownMenuItems();
    agent = agents[0];
    print(agent.toString());
    var x = await SQLiteDbProvider.db.getMaxCode(18);
    if (GlobalVariables.hdrPriceOrder.isEmpty) {
      PosTblSalesModel hdr1 = PosTblSalesModel(
          serialIdSqlite: x,
          agentId: agent.agentlID,
          payKind: 1,
          docType: 18,
          userCreate: userID,
          createDate: DateTime.now().toString(),
          printCount: 0,
          serialID: 0,
          docDate: DateTime.now().toString(),
          docCase: 0,
          docOn: 0,
          docOnID: 0,
          refNo: x.toString());
      GlobalVariables.hdrPriceOrder.add(hdr1);
      setState(() {
        _payKind = PayKind.cash;
      });
    }
    controlerDealerName.text = GlobalVariables.hdrPriceOrder[0].dealerName;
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

  late List<PosPricesModel> pos_prices_data;
  late List<DropdownMenuEntry<PosPricesModel>> dropdownLenth;
  PayKind? _payKind;
  late int selectedPayKind;
  var Api = SalesData();
  var formKey = GlobalKey<FormState>();
  var tafqit = Tafqit();
  late AgentModel agent;
  bool showDealerSearch = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        title: const Text("عروض أسعار",style: TextStyle(fontSize: 15,color: Colors.white,fontWeight: FontWeight.w500),),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,color: Colors.white,size: 21,),
          onPressed: goBack,
        ),
        actions: <Widget>[
          PopupMenuButton(
              icon: const Icon(Icons.close,color: Colors.white,),
              itemBuilder: (context) {
                return [
                  const PopupMenuItem<int>(
                    value: 0,
                    child: Text("الغاء الفاتورة",style: TextStyle(fontSize: 14,fontFamily: "alex"),),
                  ),
                ];
              },
              onSelected: (value) async {
                bool result = await InternetConnectionChecker.instance.hasConnection;
                if (result == true) {
                  if (value == 0) {
                    setState(() async {
                      var userID = GlobalVariables.hdr[0].userCreate;
                      var agent = GlobalVariables.hdr[0].agentId;
                      var x = await SQLiteDbProvider.db.getMaxCode(2);
                      GlobalVariables.hdr.clear();
                      GlobalVariables.dtl.clear();
                      if (GlobalVariables.hdr.isEmpty) {
                        PosTblSalesModel hdr1 = PosTblSalesModel(
                            serialIdSqlite: x,
                            agentId: agent,
                            payKind: 1,
                            userCreate: userID,
                            createDate: DateTime.now().toString(),
                            printCount: 0,
                            serialID: 0,
                            docDate: DateTime.now().toString(),
                            docCase: 0,
                            docOn: 0,
                            docOnID: 0,
                            refNo: x.toString());
                        GlobalVariables.hdr.add(hdr1);
                      }
                      controlerDealerName.text =
                          GlobalVariables.hdr[0].dealerName;
                    });
                  }
                }
              }),
        ],
      ),
      body: Form(
          key: formKey,
          child: Column(
            textDirection: TextDirection.rtl,
            children: [
              SizedBox(height: 10,),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  getGestureHdr(
                    const Icon(
                      Icons.attach_money,
                      size: 35,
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
                          return TextField(
                              textDirection: TextDirection.rtl,
                              controller: controller,
                              focusNode: focusNode,
                              autofocus: false,
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 14),

                              decoration: const InputDecoration(

                                  enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Color(0xff415769),width: 0.5)

                                  ),
                                  focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Color(0xff415769),width: 0.5)

                                  ),
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.symmetric(vertical: 12,horizontal: 10),

                                  hintText: 'اسم الصنف',
                                  hintStyle: TextStyle(fontSize: 14,color: Colors.black54)
                              ));
                        },
                        itemBuilder: (context, item) {
                          final x = item;
                          return ListTile(
                            title: Text(
                              style: TextStyle(fontSize: 14,color: Colors.black87,fontFamily: "alex"),
                              x.itemName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        },
                        onSelected: (item) async {
                          addItemToGrid(item);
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
                      size: 35,
                    ),
                  ),
                  IconButton(
                    onPressed: (){},
                    icon: Image.asset(
                      "assets/images/Barcode.png",
                      width: 35,
                      height: 35,
                    ),
                  ),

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
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: TextField(
                                textDirection: TextDirection.rtl,
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                style: TextStyle(fontSize: 14),
                                textAlign: TextAlign.right,
                                decoration: const InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(color: Color(0xff415769),width: 0.5)

                                    ),
                                    focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(color: Color(0xff415769),width: 0.5)

                                    ),
                                    isCollapsed: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 12,horizontal: 10),

                                    hintText: 'اسم العميل',
                                    hintStyle: TextStyle(fontSize: 14,color: Colors.black54)
                                )),
                          );
                        },
                        //   **************
                        itemBuilder: (context, dealer) {
                          final x = dealer;
                          return ListTile(

                            title: Text("${x.dealerName}", style: TextStyle(fontSize: 14,color: Colors.black87,fontFamily: "alex")),
                          );
                        },
                        onSelected: (dealer) async {
                          setState(() {
                            PriceSaleIdOfDealerSelected = dealer.salPriceID;
                            print(
                                "PriceSaleIdOfDealerSelected=$PriceSaleIdOfDealerSelected");

                            controlerDealerName.text = dealer.dealerName;
                            FocusScope.of(context).unfocus();
                            GlobalVariables.hdrPriceOrder[0].dealerId =
                                dealer.dealerID;
                            GlobalVariables.hdrPriceOrder[0].dealerIDSqlite =
                                dealer.dealerIDSqlite;
                            GlobalVariables.hdrPriceOrder[0].dealerName =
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
                      child: Text("الإجمالي", textAlign: TextAlign.center,style: TextStyle(color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 14),),
                    ),
                    Expanded(
                      flex: 12,
                      child: Text("الكمية", textAlign: TextAlign.center,style: TextStyle(color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 14),),
                    ),
                    Expanded(
                      flex: 20,
                      child: Text("السعر", textAlign: TextAlign.center,style: TextStyle(color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 14),),
                    ),
                    Expanded(
                      flex: 40,
                      child: Text("المنتج", textAlign: TextAlign.center,style: TextStyle(color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 14),),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(top: 1, bottom: 1),
                          child: buildDtl(context, index),
                        ),
                    itemCount: GlobalVariables.dtlPriceOrder.length),
              ),
              // const Divider(
              //   color: Colors.grey,
              //   thickness: 1,
              // ),

              // const Divider(
              //   color: Colors.grey,
              //   thickness: 1,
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
                onPressed: (){


                },


                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Padding(padding: EdgeInsets.only(top: 5)),

                    const Text("عدد القطع",style: TextStyle(fontSize: 14.5,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500),),
                    Padding(padding: EdgeInsets.only(top: 5)),
                    Text(
                        textDirection: TextDirection.rtl,
                        GlobalVariables
                            .hdrPriceOrder.isNotEmpty
                            ? GlobalVariables
                            .hdrPriceOrder[0].qnt
                            .toStringAsFixed(2)
                            : "0.00",style: TextStyle(fontSize: 16,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500),),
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
                onPressed: ()async{
                  showDialog(context: context, builder:(context){
                    return AlertDialog(
                      title: const Text("الحساب 1200"),
                      content: const Text("data"),
                      actions: [
                        ElevatedButton(onPressed: (){
                          Navigator.of(context).pop();
                        }, child: const Text("cancel"))
                      ],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0)
                      ),
                    );
                  });
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(padding: EdgeInsets.only(top: 5)),
                    const Text("صافي الفاتورة",style: TextStyle(fontSize: 14.5,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500),),
                    Padding(padding: EdgeInsets.only(top: 5)),
                    Text(
                        textDirection: TextDirection.rtl,
                        GlobalVariables
                            .hdrPriceOrder.isNotEmpty
                            ? GlobalVariables
                            .hdrPriceOrder[0].docNetPrice
                            .toStringAsFixed(2)
                            : "0.00",style: TextStyle(fontSize: 16,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500),)
                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  // Future openBarcode() async {
  //   await Permission.camera.request();
  //   String? barcode = await scanner.scan();
  //   if (barcode != null) {
  //     List<PosTblBarcodeDtl> item_1 =
  //         await SQLiteDbProvider.db.getItemByBarcode(barcode);
  //     List<SCTblItemsModel> item =
  //         await SQLiteDbProvider.db.getItemByID(item_1[0].itemId);
  //     addItemToGrid(
  //         item[0], item_1[0].unitId, item_1[0].codeDtl, item_1[0].barcode);
  //   }
  // }

  Future<void> addItemToGrid(SCTblItemsModel item,
      [int barcodeUnitID = 0, String codeDtl = '', String barcode = '']) async {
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
//       model= await SQLiteDbProvider.db.fillSCTblItemStocksById(agent.branchID,GlobalVariables.dtlPriceOrder[index].itemId);
//       stockChange=  model[0].currentStock;
//       print(stockChange);
//    // print(model[0].currentStock);

//     }
//     return stockChange;

//CacheHelper.getData(key: "ConnectionMode") ?model[0].currentStock  :
      print(CacheHelper.getData(key: "ConnectionMode"));
      // var x=GlobalVariables.dtlPriceOrder.firstWhere((element) => element.itemId==item.itemID);
      PosTblSalesDtlModel dtl1 = PosTblSalesDtlModel(
          recId: GlobalVariables.dtlPriceOrder.length + 1,
          serialId: 0,
          serialIdSqlite: GlobalVariables.hdrPriceOrder[0].serialIdSqlite,
          codeDtl: codeDtl == "" ? getCodeDtl(item.itemID.toString()) : codeDtl,
          branchIdDtl: agent.branchID,
          barCode: barcode,
          itemId: item.itemID,
          quantity: 1,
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
        GlobalVariables.dtlPriceOrder.add(dtl1);
        print(fillSearch[0].priceOrder);
        calc();
      });
    } catch (e) {
      print(e.toString());
    }
  }

  Widget buildDtl(BuildContext context, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 12),
      child: Container(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: 23,
              child: getGesture(
                  index,
                  Text(
                      GlobalVariables.dtlPriceOrder[index].netPrice
                          .toStringAsFixed(2),
                    textAlign: TextAlign.center,style: TextStyle(fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 15),)),
            ),
            Expanded(
              flex: 12,
              child: getGesture(
                  index,
                  Text(
                      GlobalVariables.dtlPriceOrder[index].quantity
                          .toStringAsFixed(2),
                    textAlign: TextAlign.center,style: TextStyle(fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 15),)),
            ),
            Expanded(
              flex: 20,
              child: getGesture(
                  index,
                  Text(
                      GlobalVariables.dtlPriceOrder[index].itemPrice
                          .toStringAsFixed(2),
                    textAlign: TextAlign.center,style: TextStyle(fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 15),)),
            ),
            Expanded(
              flex: 40,
              child: getGesture(
                  index,
                  Text(
                    GlobalVariables.dtlPriceOrder[index].itemName,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    textAlign: TextAlign.center,style: TextStyle(fontFamily: "alex",fontWeight: FontWeight.w400,fontSize: 14),
                  )),
            ),
          ],
        ),
      ),
    );
  }

  void goBack() {
    Navigator.pushReplacementNamed(context, HomeNewScreen.route);
  }

  String getCodeDtl(String itemCode) {
    return "${itemCode}0000000000";;
  }

  Widget getGesture(int index, Widget x) {
    return GestureDetector(
      onTap: () {
        controlerItemPrice.text =
            GlobalVariables.dtlPriceOrder[index].itemPrice.toString();
        controlerQuantity.text =
            GlobalVariables.dtlPriceOrder[index].quantity.toString();
        controlerTotalPrice.text =
            GlobalVariables.dtlPriceOrder[index].totalPrice.toString();
        controlerDiscVal.text =
            GlobalVariables.dtlPriceOrder[index].discvDtl.toString();
        controlerDiscPer.text =
            GlobalVariables.dtlPriceOrder[index].discPDtl.toString();
        controlerNote.text =
            GlobalVariables.dtlPriceOrder[index].salesDtlNote.toString();
        controlerPriceId.text =
            GlobalVariables.dtlPriceOrder[index].priceID.toString();

        showDialog(
          context: context,
          builder: (BuildContext context) => itemDtlDialog(
              context, index, GlobalVariables.dtlPriceOrder[index].priceID),
        );
      },
      child: x,
    );
  }

  Widget getGestureHdr(Widget x) {
    return GestureDetector(
      onTap: () async {
        if (GlobalVariables.hdrPriceOrder.isEmpty) {
          PosTblSalesModel hdr1 = PosTblSalesModel(
              serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(18));
          GlobalVariables.hdrPriceOrder.add(hdr1);
        }
        PosTblSalesModel hdr = GlobalVariables.hdrPriceOrder[0];
        controlerTotal.text = hdr.docTotal.toString();
        controlerDisc.text = hdr.discP.toString();
        controlerPaid.text = hdr.monyCash.toString();
        controlerRest.text = (hdr.docNetPrice - hdr.monyCash).toString();
        controlerDealerName.text = hdr.dealerName;
        selectedPayKind = hdr.payKind;
        showDialog(
            context: context,
            builder: (BuildContext context) => StatefulBuilder(
                builder: (context, StateSetter setState) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      content: SingleChildScrollView(
                        child: Column(
                            textDirection: TextDirection.rtl,
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              // Row(
                              //   children: <Widget>[
                              //     Expanded(
                              //       flex: 1,
                              //       child: Radio(
                              //         activeColor: Colors.blue,
                              //         value: PayKind.visa,
                              //         groupValue: _payKind,
                              //         onChanged: (PayKind? value) {
                              //           setState(
                              //             () {
                              //               _payKind = value;
                              //               GlobalVariables.hdrPriceOrder[0].payKind = 5;
                              //               selectedPayKind = 5;
                              //               print(
                              //                   "PayKind Value :  ${GlobalVariables.hdrPriceOrder[0].payKind}");
                              //             },
                              //           );
                              //         },
                              //       ),
                              //     ),
                              //     const Text(
                              //       ' بطاقة',
                              //       style: TextStyle(
                              //           fontSize: 16,
                              //           fontWeight: FontWeight.bold),
                              //     ),
                              //     Expanded(
                              //       flex: 1,
                              //       child: Radio(
                              //         activeColor: Colors.blue,
                              //         value: PayKind.agel,
                              //         groupValue: _payKind,
                              //         onChanged: (PayKind? value) {
                              //           setState(
                              //             () {
                              //               _payKind = value;
                              //               GlobalVariables.hdrPriceOrder[0].payKind = 2;
                              //               selectedPayKind = 2;
                              //             },
                              //           );
                              //         },
                              //       ),
                              //     ),
                              //     const Text(
                              //       'أجل',
                              //       style: TextStyle(
                              //           fontSize: 16,
                              //           fontWeight: FontWeight.bold),
                              //     ),
                              //     Expanded(
                              //       flex: 1,
                              //       child: Radio(
                              //         activeColor: Colors.blue,
                              //         value: PayKind.cash,
                              //         groupValue: _payKind,
                              //         onChanged: (PayKind? value) {
                              //           setState(() {
                              //             _payKind = value;
                              //             GlobalVariables.hdrPriceOrder[0].payKind = 1;
                              //             selectedPayKind = 1;
                              //           });
                              //         },
                              //       ),
                              //     ),
                              //     const Text(
                              //       'نقدي',
                              //       style: TextStyle(
                              //           fontSize: 16,
                              //           fontWeight: FontWeight.bold),
                              //     ),
                              //   ],
                              // ),
                              const SizedBox(
                                height: 10.0,
                              ),
                              SizedBox(
                                child: SingleChildScrollView(
                                  child: Column(
                                    textDirection: TextDirection.rtl,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                          textDirection: TextDirection.rtl,
                                          "الإجمالي",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                                      const SizedBox(
                                       height: 12.0,
                                      ),
                                      Container(
                                          height: 45,
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12.0),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.black54,width: 0.5),
                                            borderRadius: const BorderRadius
                                                .all(Radius.circular(
                                                5.0) //                 <--- border radius here
                                            ),
                                          ),
                                          child: Text(
                                              textDirection: TextDirection.rtl,
                                              GlobalVariables
                                                  .hdrPriceOrder[0].docTotal
                                                  .toString()))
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
                                      const Text(
                                          textDirection: TextDirection.rtl,
                                          "الخصم",style: TextStyle(fontFamily: "alex",fontSize: 13),),
                                      const SizedBox(
                                        height: 12.0,
                                      ),
                                      Focus(
                                        child: TextField(
                                          controller: controlerDisc,
                                          textDirection: TextDirection.rtl,
                                          showCursor: false,
                                          style: TextStyle(fontSize: 13,fontFamily: "alex"),
                                          keyboardType: TextInputType.number,
                                          onTap: () => controlerDisc.selection =
                                              TextSelection(
                                                  baseOffset: 0,
                                                  extentOffset: controlerDisc
                                                      .value.text.length),
                                          onChanged: (text) {
                                            setState(() {
                                              GlobalVariables.hdrPriceOrder[0]
                                                  .discP = double.parse(text);
                                            });
                                          },
                                          decoration: InputDecoration(
                                              prefixIcon: Icon(Icons.percent),
                                              isCollapsed: true,
                                              contentPadding: EdgeInsets.symmetric(vertical: 12,horizontal: 5),
                                              enabledBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(color: Colors.black54,width: 0.5)
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(color: Colors.black54,width: 0.5)

                                              )

                                          ),
                                        ),
                                        onFocusChange: (hasFocus) {
                                          if (hasFocus == false) {
                                            FocusScope.of(context).unfocus();
                                            calc();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 20.0,
                              ),
                              // SizedBox(
                              //   height: 35,
                              //   child: Row(
                              //     textDirection: TextDirection.rtl,
                              //     children: [
                              //       const Text(
                              //           textDirection: TextDirection.rtl,
                              //           "المدفوع"),
                              //       const SizedBox(
                              //         width: 10.0,
                              //       ),
                              //       Expanded(
                              //         child: Focus(
                              //           child: TextField(
                              //             controller: controlerPaid,
                              //             textDirection: TextDirection.rtl,
                              //             showCursor: false,
                              //             keyboardType: TextInputType.number,
                              //             onTap: () => controlerPaid.selection =
                              //                 TextSelection(
                              //                     baseOffset: 0,
                              //                     extentOffset: controlerPaid
                              //                         .value.text.length),
                              //             onChanged: (text) {
                              //               setState(() {
                              //                 GlobalVariables.hdrPriceOrder[0].monyCash =
                              //                     double.parse(text);
                              //               });
                              //             },
                              //             decoration: const InputDecoration(
                              //                 border: OutlineInputBorder()),
                              //           ),
                              //           onFocusChange: (hasFocus) {
                              //             if (hasFocus == false) {
                              //               FocusScope.of(context).unfocus();
                              //             }
                              //           },
                              //         ),
                              //       ),
                              //     ],
                              //   ),
                              // ),
                              // const SizedBox(
                              //   height: 10.0,
                              // ),
                              // SizedBox(
                              //   height: 35,
                              //   child: Row(
                              //     textDirection: TextDirection.rtl,
                              //     children: [
                              //       const Text(
                              //           textDirection: TextDirection.rtl,
                              //           "الباقي"),
                              //       const SizedBox(
                              //         width: 10.0,
                              //       ),
                              //       Expanded(
                              //         child: Container(
                              //             height: 35,
                              //             padding: const EdgeInsets.all(6.0),
                              //             decoration: BoxDecoration(
                              //               border: Border.all(
                              //                   color: Colors.black54),
                              //               borderRadius: const BorderRadius
                              //                   .all(Radius.circular(
                              //                       5.0) //                 <--- border radius here
                              //                   ),
                              //             ),
                              //             child: Text(
                              //                 textDirection: TextDirection.rtl,
                              //                 (GlobalVariables
                              //                             .hdr[0].docNetPrice -
                              //                         GlobalVariables
                              //                             .hdr[0].monyCash)
                              //                     .toStringAsFixed(2))),
                              //       ),
                              //     ],
                              //   ),
                              // ),

                              SizedBox(
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        const Text("اسم العميل ",style: TextStyle(fontFamily: "alex",fontSize: 13),),
                                        SizedBox(height: 12,),

                                        TypeAheadField<PosTblDealersModel>(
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
                                      builder:
                                          (context, controller, focusNode) {
                                        return Padding(
                                          padding: const EdgeInsets.all(0),
                                          child: TextField(
                                              textDirection: TextDirection.rtl,
                                              controller: controller,
                                              focusNode: focusNode,
                                              autofocus: false,
                                              style: TextStyle(fontSize: 13),
                                              decoration: const InputDecoration(
                                                  isCollapsed: true,
                                                  contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                                                  enabledBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(color: Colors.black54,width: 0.5)
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(color: Colors.black54,width: 0.5)
                                                  )
                                              )),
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
                                          GlobalVariables.hdrPriceOrder[0]
                                              .dealerId = dealer.dealerID;
                                          GlobalVariables.hdrPriceOrder[0]
                                              .dealerIDSqlite =
                                              dealer.dealerIDSqlite;
                                          GlobalVariables.hdrPriceOrder[0]
                                              .dealerName = dealer.dealerName;
                                          GlobalVariables.defaultPriceId =
                                              dealer.priceListID;
                                        });
                                      },
                                    ),
                                  ]),
                                ),
                              ),
                              SizedBox(height: 20,),

                              SizedBox(
                                child: SingleChildScrollView(
                                  child: Column(
                                    textDirection: TextDirection.rtl,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                          textDirection: TextDirection.rtl,
                                          "ملاحظات",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                                      const SizedBox(
                                        height: 12.0,
                                      ),
                                      TextField(
                                        controller: controlerHdrNote,
                                        textDirection: TextDirection.rtl,
                                          style: TextStyle(fontSize: 13),
                                          decoration: const InputDecoration(
                                              isCollapsed: true,
                                              contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                                              enabledBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(color: Colors.black54,width: 0.5)
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(color: Colors.black54,width: 0.5)
                                              )
                                          )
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
                              GlobalVariables.hdrPriceOrder[0].discP =
                                  double.parse(controlerDisc.text);
                              GlobalVariables.hdrPriceOrder[0].monyCash =
                                  double.parse(controlerPaid.text);
                              GlobalVariables.hdrPriceOrder[0].note =
                                  controlerHdrNote.text;
                              GlobalVariables.hdrPriceOrder[0].payKind =
                                  selectedPayKind;
                              GlobalVariables.hdrPriceOrder[0].payKind;

                              calc();
                            });
                            var a = await SQLiteDbProvider.db.readTableData(
                                "SELECT * FROM SC_TblItemStocks");
                            print(a);

                            Navigator.of(context).pop();
                          },
                          child: const Text('متابعة',style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w400,color: Colors.white),),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xff5D8AA8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)
                              )),
                          onPressed: () async {
                            if (GlobalVariables.hdrPriceOrder.isNotEmpty &&
                                GlobalVariables.dtlPriceOrder.isNotEmpty &&
                                GlobalVariables.hdrPriceOrder[0].dealerId != null){
                              setState(() {
                              GlobalVariables.hdrPriceOrder[0].docTotal =
                                  double.parse(controlerTotal.text);
                              GlobalVariables.hdrPriceOrder[0].discP =
                                  double.parse(controlerDisc.text);
                              GlobalVariables.hdrPriceOrder[0].monyCash =
                                  double.parse(controlerPaid.text);
                              GlobalVariables.hdrPriceOrder[0].note =
                                  controlerHdrNote.text;
                              calc();
                            });
                            // final snackBar = SnackBar(
                            //   content: const Text('تم الحفظ بنجاح'),
                            //   action: SnackBarAction(
                            //     label: 'تنبيه',
                            //     onPressed: () {},
                            //   ),
                            // );
                            var checker_Connection_Mode =
                                CacheHelper.getData(key: "ConnectionMode");

                            bool result =
                                await InternetConnectionChecker.instance.hasConnection;
                            if (result == true &&
                                checker_Connection_Mode == true) {
                              print(
                                  "checker_Connection_Mode_Value=====$checker_Connection_Mode");
                              print("Value Of Result = $result");
                              print("========DeforeDone-====");

                              try {
                                final response = await Api.salesInsert(
                                    GlobalVariables.hdrPriceOrder,
                                    GlobalVariables.dtlPriceOrder);
                                if (response[0]["Result"] == "O.K") {
                                  await SQLiteDbProvider.db.updateListProducts(
                                      GlobalVariables.dtlPriceOrder);

                                  List<PosTblDealersModel> dealerNum;
                                  if (GlobalVariables
                                          .hdrPriceOrder[0].dealerId ==
                                      0) {
                                    dealerNum = await SQLiteDbProvider.db
                                        .getDealerByIDSqlite(GlobalVariables
                                            .hdr[0].dealerIDSqlite
                                            .toString());
                                  } else {
                                    dealerNum = await SQLiteDbProvider.db
                                        .getDealerById(GlobalVariables
                                            .hdrPriceOrder[0].dealerId
                                            .toString());
                                  }
                                  setState(() async {
                                    Navigator.pop(context);
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) =>
                                          saveInvoiceDialog(
                                              context: context,
                                              printEvent: () async {
                                                Navigator.push(context, MaterialPageRoute(builder: (context) {
                                                  return BluetoothScreen3();
                                                }));
                                                // var userID = GlobalVariables
                                                //     .hdr[0].userCreate;
                                                // var agent = GlobalVariables
                                                //     .hdr[0].agentId;
                                                // var x = await SQLiteDbProvider
                                                //     .db
                                                //     .getMaxCode(18);
                                                // GlobalVariables.hdrPriceOrder
                                                //     .clear();
                                                // GlobalVariables.dtlPriceOrder
                                                //     .clear();
                                                // PosTblSalesModel hdr1 =
                                                //     PosTblSalesModel(
                                                //         serialIdSqlite: x,
                                                //         agentId: agent,
                                                //         docType: 2,
                                                //         payKind: 1,
                                                //         userCreate: userID,
                                                //         createDate:
                                                //             DateTime.now()
                                                //                 .toString(),
                                                //         printCount: 0,
                                                //         serialID: 0,
                                                //         docDate: DateTime.now()
                                                //             .toString(),
                                                //         docCase: 0,
                                                //         docOn: 0,
                                                //         docOnID: 0,
                                                //         refNo: x.toString());
                                                // GlobalVariables.hdrPriceOrder
                                                //     .add(hdr1);
                                                // Navigator.pop(context);
                                              },
                                              Type: 0,
                                              whatsEvent: () async {
                                                File file =
                                                    await generatePdfAndsendtowhatsapp(
                                                  DataOfDtl: GlobalVariables
                                                      .dtlPriceOrder,
                                                  DataOfHdr: GlobalVariables
                                                      .hdrPriceOrder,
                                                );
                                                await WhatsappShare.isInstalled(
                                                        package:
                                                            Package.whatsapp)
                                                    .then((val) async {
                                                  await WhatsappShare.shareFile(
                                                    phone:
                                                        '2${dealerNum[0].mobile}',
                                                    filePath: [(file.path)],
                                                  ).catchError((error) {});
                                                });
                                                var userID = GlobalVariables
                                                    .hdr[0].userCreate;
                                                var agent = GlobalVariables
                                                    .hdr[0].agentId;
                                                var x = await SQLiteDbProvider
                                                    .db
                                                    .getMaxCode(18);
                                                GlobalVariables.hdrPriceOrder
                                                    .clear();
                                                GlobalVariables.dtlPriceOrder
                                                    .clear();
                                                PosTblSalesModel hdr1 =
                                                    PosTblSalesModel(
                                                        serialIdSqlite: x,
                                                        agentId: agent,
                                                        payKind: 1,
                                                        userCreate: userID,
                                                        docType: 18,
                                                        createDate:
                                                            DateTime.now()
                                                                .toString(),
                                                        printCount: 0,
                                                        serialID: 0,
                                                        docDate: DateTime.now()
                                                            .toString(),
                                                        docCase: 0,
                                                        docOn: 0,
                                                        docOnID: 0,
                                                        refNo: x.toString());
                                                GlobalVariables.hdrPriceOrder
                                                    .add(hdr1);
                                                Navigator.pop(context);
                                              },
                                              finishEvent: () async {
                                                var userID = GlobalVariables
                                                    .hdr[0].userCreate;
                                                var agent = GlobalVariables
                                                    .hdr[0].agentId;
                                                var x = await SQLiteDbProvider
                                                    .db
                                                    .getMaxCode(18);
                                                GlobalVariables.hdrPriceOrder
                                                    .clear();
                                                GlobalVariables.dtlPriceOrder
                                                    .clear();
                                                PosTblSalesModel hdr1 =
                                                    PosTblSalesModel(
                                                        serialIdSqlite: x,
                                                        agentId: agent,
                                                        payKind: 1,
                                                        docType: 18,
                                                        userCreate: userID,
                                                        createDate:
                                                            DateTime.now()
                                                                .toString(),
                                                        printCount: 0,
                                                        serialID: 0,
                                                        docDate: DateTime.now()
                                                            .toString(),
                                                        docCase: 0,
                                                        docOn: 0,
                                                        docOnID: 0,
                                                        refNo: x.toString());
                                                GlobalVariables.hdrPriceOrder
                                                    .add(hdr1);
                                                Navigator.pop(context);
                                              },
                                              invoiceNum: GlobalVariables
                                                  .hdr[0].serialIdSqlite
                                                  .toString()),
                                    );
                                    if (_payKind == PayKind.cash) {
                                      await SQLiteDbProvider.db.addCashInvoice(
                                          GlobalVariables
                                              .hdrPriceOrder[0].docNetPrice);
                                    } else if (_payKind == PayKind.agel) {
                                      await SQLiteDbProvider.db.addCashInvoice(
                                          GlobalVariables
                                              .hdrPriceOrder[0].monyCash);
                                      await SQLiteDbProvider.db
                                          .addBalanceToDealerBalanceById(
                                              GlobalVariables
                                                  .hdrPriceOrder[0].dealerId!,
                                              (GlobalVariables
                                                      .hdr[0].docNetPrice -
                                                  GlobalVariables
                                                      .hdr[0].monyCash));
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
                              //  GlobalVariables.hdrPriceOrder[0].serialIdSqlite
                              //   GlobalVariables.hdrPriceOrder[0].dealerId
                              //  'CREATE TABLE Pos_TblDealers (DealerID INTEGER,StoreId INTEGER,DealerCode TEXT,DealerName TEXT,GlRefID INTEGER,GlRefCode TEXT,DealerCat TEXT,SalPriceID INTEGER,PriceListID INTEGER,AllowCredit INTEGER,CreditLimit NUMERIC,AgentID INTEGER,RegionID INTEGER,Mobile Text,Address Text,Segel Text,TaxCard Text,DealerIDSqlite INTEGER)',

                              //   GlobalVariables.hdrPriceOrder[0].docTotal =
                              //       double.parse(controlerTotal.text);
                              //   GlobalVariables.hdrPriceOrder[0].discP =
                              //       double.parse(controlerDisc.text);
                              //   GlobalVariables.hdrPriceOrder[0].monyCash =
                              //       double.parse(controlerPaid.text);
                              //   GlobalVariables.hdrPriceOrder[0].note = controlerHdrNote.text;
                              //   calc();

                              // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                              //  }
                            } else {
                              int? result = await SQLiteDbProvider.db
                                  .saveSalesInv(
                                  hdr: GlobalVariables.hdrPriceOrder[0],
                                  dtl: GlobalVariables.dtlPriceOrder);
                              await SQLiteDbProvider.db.updateListProducts(
                                  GlobalVariables.dtlPriceOrder);

                              List<PosTblDealersModel> dealerNum;
                              if (GlobalVariables.hdrPriceOrder[0].dealerId ==
                                  0) {
                                dealerNum = await SQLiteDbProvider.db
                                    .getDealerByIDSqlite(GlobalVariables
                                    .hdr[0].dealerIDSqlite
                                    .toString());
                              } else {
                                dealerNum = await SQLiteDbProvider.db
                                    .getDealerById(GlobalVariables
                                    .hdr[0].dealerId
                                    .toString());
                              }
                              //   dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrPriceOrder[0].dealerId.toString());
                              //   if(dealerNum[0] !=0){

                              // dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdrPriceOrder[0].dealerId.toString());
                              //  print(dealerNum[0].mobile);

                              // } else if (dealerNum == 0){

                              // dealerNum= await SQLiteDbProvider.db.getDealerSqliteDealerid (GlobalVariables.hdrPriceOrder[0].dealerIDSqlite.toString());
                              // print(dealerNum[0].mobile);

                              // }
                              print(" Result ============== ${result}");
                              //  if ( result == 1) {
                              Navigator.pop(context);
                              showDialog(
                                context: context,
                                builder: (BuildContext context) =>
                                    saveInvoiceDialog(
                                        context: context,
                                        Type: 0,
                                        printEvent: () async {
                                          Navigator.push(context,
                                              MaterialPageRoute(
                                                  builder: (context) {
                                                    return BluetoothScreen3();
                                                  }));
                                          //  final pdf =  await generatePdfAndPrinting(
                                          //    DataOfDtl: GlobalVariables.dtlPriceOrder,
                                          //       DataOfHdr: GlobalVariables.hdrPriceOrder,
                                          //       );
                                          //   AppNavigator.navigateTo(context, BluPrintPage());
                                          // var userID = GlobalVariables
                                          //     .hdrPriceOrder[0].userCreate;
                                          // var agent = GlobalVariables
                                          //     .hdrPriceOrder[0].agentId;
                                          // var x = await SQLiteDbProvider.db
                                          //     .getMaxCode(18);
                                          // GlobalVariables.hdrPriceOrder.clear();
                                          // GlobalVariables.dtlPriceOrder.clear();
                                          // PosTblSalesModel hdr1 =
                                          //     PosTblSalesModel(
                                          //         serialIdSqlite: x,
                                          //         agentId: agent,
                                          //         docType: 18,
                                          //         payKind: 1,
                                          //         userCreate: userID,
                                          //         createDate:
                                          //             DateTime.now().toString(),
                                          //         printCount: 0,
                                          //         serialID: 0,
                                          //         docDate:
                                          //             DateTime.now().toString(),
                                          //         docCase: 0,
                                          //         docOn: 0,
                                          //         docOnID: 0,
                                          //         refNo: x.toString());
                                          // GlobalVariables.hdrPriceOrder
                                          //     .add(hdr1);
                                          // Navigator.pop(context);
                                        },
                                        whatsEvent: () async {
                                          File file =
                                          await generatePdfAndsendtowhatsapp(
                                            DataOfDtl:
                                            GlobalVariables.dtlPriceOrder,
                                            DataOfHdr:
                                            GlobalVariables.hdrPriceOrder,
                                          );
                                          print(" File Name : ${file.path}");
                                          //    print(dealerNum[0].mobile);
                                          await WhatsappShare.isInstalled(
                                              package: Package.whatsapp)
                                              .then((val) async {
                                            await WhatsappShare.shareFile(
                                              phone: '2${dealerNum[0].mobile}',
                                              //  phone: '201200082076',
                                              filePath: ["${file.path}"],
                                            ).catchError((error) {
                                              print(error.toString());
                                            });
                                          });
                                          var userID = GlobalVariables
                                              .hdrPriceOrder[0].userCreate;
                                          var agent = GlobalVariables
                                              .hdrPriceOrder[0].agentId;
                                          var x = await SQLiteDbProvider.db
                                              .getMaxCode(18);
                                          GlobalVariables.hdrPriceOrder.clear();
                                          GlobalVariables.dtlPriceOrder.clear();
                                          PosTblSalesModel hdr1 =
                                          PosTblSalesModel(
                                              serialIdSqlite: x,
                                              agentId: agent,
                                              payKind: 1,
                                              docType: 18,
                                              userCreate: userID,
                                              createDate:
                                              DateTime.now().toString(),
                                              printCount: 0,
                                              serialID: 0,
                                              docDate:
                                              DateTime.now().toString(),
                                              docCase: 0,
                                              docOn: 0,
                                              docOnID: 0,
                                              refNo: x.toString());
                                          GlobalVariables.hdrPriceOrder
                                              .add(hdr1);
                                          Navigator.pop(context);
                                        },
                                        finishEvent: () async {
                                          var userID = GlobalVariables
                                              .hdrPriceOrder[0].userCreate;
                                          var agent = GlobalVariables
                                              .hdrPriceOrder[0].agentId;
                                          var x = await SQLiteDbProvider.db
                                              .getMaxCode(18);
                                          GlobalVariables.hdrPriceOrder.clear();
                                          GlobalVariables.dtlPriceOrder.clear();
                                          PosTblSalesModel hdr1 =
                                          PosTblSalesModel(
                                              serialIdSqlite: x,
                                              agentId: agent,
                                              payKind: 1,
                                              docType: 18,
                                              userCreate: userID,
                                              createDate:
                                              DateTime.now().toString(),
                                              printCount: 0,
                                              serialID: 0,
                                              docDate:
                                              DateTime.now().toString(),
                                              docCase: 0,
                                              docOn: 0,
                                              docOnID: 0,
                                              refNo: x.toString());
                                          GlobalVariables.hdrPriceOrder
                                              .add(hdr1);
                                          Navigator.pop(context);
                                        },
                                        invoiceNum: GlobalVariables
                                            .hdr[0].serialIdSqlite
                                            .toString()),
                              );
                              if (_payKind == PayKind.cash) {
                                await SQLiteDbProvider.db.addCashInvoice(
                                    GlobalVariables
                                        .hdrPriceOrder[0].docNetPrice);
                              } else if (_payKind == PayKind.agel) {
                                await SQLiteDbProvider.db.addCashInvoice(
                                    GlobalVariables.hdrPriceOrder[0].monyCash);
                                await SQLiteDbProvider.db
                                    .addBalanceToDealerBalanceById(
                                    GlobalVariables
                                        .hdrPriceOrder[0].dealerId!,
                                    (GlobalVariables
                                        .hdrPriceOrder[0].docNetPrice -
                                        GlobalVariables
                                            .hdrPriceOrder[0].monyCash));
                              }  else if (_payKind == PayKind.visa) {}

                              calc();
                              //   }
                              // }else {
                              //   print("Wrong happen");

                              // }
                            }
                            }
                          },
                          child: const Text('حفظ',style: TextStyle(fontWeight: FontWeight.w400,fontFamily: "alex",fontSize: 14,color: Colors.white),),
                        ),
                      ],
                    )));
      },
      child: x,
    );
  }

  var controlerItemName = TextEditingController();
  var controlerDealerName = TextEditingController();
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
//   model = await SQLiteDbProvider.db.fillSCTblItemStocksById( agent.branchID,GlobalVariables.dtlPriceOrder[index].itemId);
//    print(model.toString());
// Future <num>change()async{
//    if( CacheHelper.getData(key: "ConnectionMode")) {
//       model= await SQLiteDbProvider.db.fillSCTblItemStocksById(agent.branchID,GlobalVariables.dtlPriceOrder[index].itemId);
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
      builder: (context, StateSetter setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(
            textDirection: TextDirection.rtl,
            GlobalVariables.dtlPriceOrder[index].itemName,style: TextStyle(fontSize: 15,fontFamily: "alex"),textAlign: TextAlign.center,),
        content: SingleChildScrollView(
          child: Column(
            textDirection: TextDirection.rtl,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(height: 20,),

              const Text(
                "خطة التسعير",
                style: TextStyle(fontSize: 13.5,fontFamily: "alex"),
              ),
             SizedBox(height: 5,),
              DropdownButtonFormField<PosPricesModel>(
                value: selectedPriceModel,
                onChanged: (PosPricesModel? newValue) async {
                  setState(() {
                    selectedPriceModel = newValue;
                    //  print("value ${GlobalVariables.dtlPriceOrder[index].itemId}");
                    priceID = newValue!.priceId;
                    GlobalVariables.dtlPriceOrder[index].priceID =
                        newValue.priceId;
                    print("*/*/*/*/*/*/*/*/*/*/*/*/*");
                    print(priceID);
                    print("*/*/*/*/*/*/*/*/*/*/*/*/*");
                    print(newValue.priceId);
                    print("*/*/*/*/*/*/*/*/*/*/*/*/*");
                    print(selectedPriceModel?.priceId);
                  });
                  x = await SQLiteDbProvider.db.getItemPriceByPriceId(
                      selectedPriceModel!.priceId,
                      GlobalVariables.dtlPriceOrder[index].itemId);
                  setState(() {
                    GlobalVariables.dtlPriceOrder[index].itemPrice =
                        x[0].itemPrice1;
                    ischange = true;
                    print(" value====*${x[0].itemPrice1}");
                    controlerItemPrice.text = x[0].itemPrice1.toString();
                    print(
                        " value=====********${GlobalVariables.dtlPriceOrder[index].itemPrice}");
                    print(
                        "Value ===> defaultPriceId == ${GlobalVariables.defaultPriceId}");
                  });
                },
                items: pos_prices_data.map((PosPricesModel priceModel) {
                  return DropdownMenuItem<PosPricesModel>(
                    value: priceModel,
                    child: Text(priceModel.priceDisc,style: TextStyle(fontSize: 13.5,fontFamily: "alex"),),
                  );
                }).toList(),
              ),
              const SizedBox(
                height: 20,
              ),
              Container(
                child: SingleChildScrollView(
                  child: Column(
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(textDirection: TextDirection.rtl, "الوحدة",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                      const SizedBox(
                        height: 12.0,
                      ),
                      Container(
                          height: 42,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black54,width: 0.5),
                            borderRadius: const BorderRadius.all(
                                Radius.circular(
                                    5.0) //                 <--- border radius here
                            ),
                          ),
                          child: Text(
                              textDirection: TextDirection.rtl,
                              GlobalVariables.dtlPriceOrder[index].unitName,style: TextStyle(fontFamily: "alex",fontSize: 13),)),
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
                      const Text(textDirection: TextDirection.rtl, "سعر البيع",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                      const SizedBox(
                        height: 12.0,
                      ),
                      TextField(
                        controller: controlerItemPrice,
                        textDirection: TextDirection.rtl,
                        showCursor: false,
                          style: TextStyle(fontFamily: "alex",fontSize: 14),

                          keyboardType: TextInputType.number,
                        onTap: () => controlerItemPrice.selection =
                            TextSelection(
                                baseOffset: 0,
                                extentOffset:
                                controlerItemPrice.value.text.length),
                        onChanged: (text) {
                          setState(() {
                            GlobalVariables.dtlPriceOrder[index].itemPrice =
                                double.parse(text);
                            ischange = false;
                          });
                        },
                        decoration: InputDecoration(
                          isCollapsed: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black54,width: 0.5)
                          ),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black54,width: 0.5)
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
                      const Text(textDirection: TextDirection.rtl, "الكمية",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                      const SizedBox(
                       height: 12.0,
                      ),
                      Focus(
                        child: TextField(
                          controller: controlerQuantity,
                          textDirection: TextDirection.rtl,
                          showCursor: false,
                          keyboardType: TextInputType.number,
                          onTap: () => controlerQuantity.selection =
                              TextSelection(
                                  baseOffset: 0,
                                  extentOffset:
                                  controlerQuantity.value.text.length),
                          onChanged: (text) {
                            setState(() {
                              GlobalVariables.dtlPriceOrder[index].quantity =
                                  double.parse(text);
                            });
                          },
                            style: const TextStyle(fontSize: 13,fontFamily: "alex"),
                            decoration: const InputDecoration(
                                isCollapsed: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.black54,width: 0.5)
                                ),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.black54,width: 0.5)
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
                      const Text(
                          textDirection: TextDirection.rtl, "اجمالي السعر",style: TextStyle(fontFamily: 'alex',fontSize: 13),),
                      const SizedBox(
                        height: 12.0,
                      ),
                      Container(
                          height: 41,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black54,width: 0.5),
                            borderRadius: const BorderRadius.all(
                                Radius.circular(
                                    5.0) //                 <--- border radius here
                            ),
                          ),
                          child: Text(
                              style: TextStyle(fontSize: 14,fontFamily: "alex"),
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
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(textDirection: TextDirection.rtl, "خصم قيمة",style: TextStyle(fontFamily: "alex",fontSize: 13),),
                      const SizedBox(
                        height: 12.0,
                      ),
                      Focus(
                        child: TextField(
                          style: TextStyle(
                            fontSize: 12.0,
                          ),
                          controller: controlerDiscVal,
                          textDirection: TextDirection.rtl,
                          showCursor: false,
                          keyboardType: TextInputType.number,
                          onTap: () => controlerDiscVal.selection =
                              TextSelection(
                                  baseOffset: 0,
                                  extentOffset:
                                  controlerDiscVal.value.text.length),
                          onChanged: (text) {
                            setState(() {
                              GlobalVariables.dtlPriceOrder[index].discvDtl =
                                  double.parse(text);
                            });
                          },
                          decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 0.0, horizontal: 0.0),
                              border: OutlineInputBorder()),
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
                      const Text(textDirection: TextDirection.rtl, "خصم نسبة",style: TextStyle(fontFamily: "alex",fontSize: 13),),
                      const SizedBox(
                        height: 12.0,
                      ),
                      TextField(
                        style: const TextStyle(
                            fontSize: 14.0,
                            fontFamily: "alex"
                        ),
                        controller: controlerDiscPer,
                        textDirection: TextDirection.ltr,
                        showCursor: false,
                        keyboardType: TextInputType.number,
                        onTap: () => controlerDiscPer.selection = TextSelection(
                            baseOffset: 0,
                            extentOffset: controlerDiscPer.value.text.length),
                        onChanged: (text) {
                          setState(() {
                            GlobalVariables.dtlPriceOrder[index].discPDtl =
                                double.parse(text);
                          });
                        },
                          decoration: const InputDecoration(
                              isCollapsed: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black54,width: 0.5)
                              ),
                              focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black54,width: 0.5)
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
                      const Text(textDirection: TextDirection.rtl, "ملاحظات",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                      const SizedBox(
                        height: 12.0,
                      ),
                      TextField(
                        controller: controlerNote,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontSize: 13,fontFamily: "alex"),

                        decoration:
                        const InputDecoration(
                            isCollapsed: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                            enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black54,width: 0.5)
                            ),
                            focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black54,width: 0.5)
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
                      const Text(textDirection: TextDirection.rtl, "رصيد الصنف",style: TextStyle(fontFamily: "alex",fontSize: 13),),
                      const SizedBox(
                        height: 12.0,
                      ),
                      Container(
                          height: 41,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black54,width: 0.5),
                            borderRadius: const BorderRadius.all(
                                Radius.circular(
                                    5.0) //                 <--- border radius here
                            ),
                          ),
                          child: Text(
                              textDirection: TextDirection.rtl,
                              style: TextStyle(fontSize: 14,fontFamily: "alex"),                              //  CacheHelper.getData(key: "ConnectionMode") ? stockChange.toString() :
                              GlobalVariables.dtlPriceOrder[index].stockQuantity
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
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xffBF4F51),shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5))),

            onPressed: () async {
              try {
                setState(() {
                  GlobalVariables.dtlPriceOrder.removeAt(index);
                  calc();
                });

                Navigator.of(context).pop();
              } catch (e) {
                print(e.toString());
              }
            },
            child: const Text('حذف من الفاتورة',style: TextStyle(fontFamily: "alex",fontSize: 13.5,color: Colors.white),),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xff5D8AA8),shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5))),

            onPressed: () async {
              setState(() {
                if (ischange == true) {
                  GlobalVariables.dtlPriceOrder[index].itemPrice =
                      x[0].itemPrice1;
                } else {
                  GlobalVariables.dtlPriceOrder[index].itemPrice =
                      double.parse(controlerItemPrice.text);
                }

                GlobalVariables.dtlPriceOrder[index].quantity =
                    double.parse(controlerQuantity.text);
                GlobalVariables.dtlPriceOrder[index].totalPrice =
                    double.parse(controlerTotalPrice.text);
                GlobalVariables.dtlPriceOrder[index].discvDtl =
                    double.parse(controlerDiscVal.text);
                GlobalVariables.dtlPriceOrder[index].discPDtl =
                    double.parse(controlerDiscPer.text);
                GlobalVariables.dtlPriceOrder[index].salesDtlNote =
                    controlerNote.text;
                if (_payKind == PayKind.cash) {
                  setState(() {
                    _payKind = PayKind.cash;
                    GlobalVariables.hdrPriceOrder[0].payKind = 1;
                  });
                } else if (_payKind == PayKind.agel) {
                  setState(() {
                    _payKind = PayKind.agel;
                    GlobalVariables.hdrPriceOrder[0].payKind = 2;
                  });
                } else {
                  setState(() {
                    _payKind = PayKind.visa;
                    GlobalVariables.hdrPriceOrder[0].payKind = 5;
                  });
                }

                //  selectedPriceModel = pos_prices_data[0];

                calc();
              });
              Navigator.of(context).pop();
              // print("PayKindFromSql : - ${GlobalVariables.hdrPriceOrder[0].payKind}");
              print(GlobalVariables.hdrPriceOrder[0].docNetPrice);
              //  var a=  await SQLiteDbProvider.db.readTableData("SELECT * FROM BoxCash");
              //  print(a);
            },
            child: const Text('متابعة',style: TextStyle(fontSize: 13.5,fontFamily: "alex",color: Colors.white),),
          ),
        ],
      ),
    );
  }

  double netTot = 0;
  Future<void> calc() async {
    GlobalVariables.hdrPriceOrder[0].qnt = 0;
    netTot = 0;
    for (var i = 0; i < GlobalVariables.dtlPriceOrder.length; i++) {
      GlobalVariables.dtlPriceOrder[i].recId = i + 1;
      GlobalVariables.hdrPriceOrder[0].qnt +=
          GlobalVariables.dtlPriceOrder[i].quantity;
      GlobalVariables.dtlPriceOrder[i].totalCost =
          GlobalVariables.dtlPriceOrder[i].itemCost *
              GlobalVariables.dtlPriceOrder[i].quantity *
              GlobalVariables.dtlPriceOrder[i].convParm;
      GlobalVariables.dtlPriceOrder[i].totalPrice =
          GlobalVariables.dtlPriceOrder[i].itemPrice *
              GlobalVariables.dtlPriceOrder[i].quantity;
      GlobalVariables.dtlPriceOrder[i].taxDtlval1 = ((GlobalVariables
                  .dtlPriceOrder[i].totalPrice -
              (GlobalVariables.dtlPriceOrder[i].totalPrice *
                  GlobalVariables.dtlPriceOrder[i].discPDtl /
                  100) +
              GlobalVariables.dtlPriceOrder[i].totAddDtl -
              ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                  GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                  100) +
              GlobalVariables.dtlPriceOrder[i].totAddDtl2 -
              ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl -
                      ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                              (GlobalVariables.dtlPriceOrder[i].totalPrice *
                                  GlobalVariables.dtlPriceOrder[i].discPDtl /
                                  100) +
                              GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                          GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl2) *
                  GlobalVariables.dtlPriceOrder[i].discPDtl3 /
                  100) -
              GlobalVariables.dtlPriceOrder[i].discvDtl -
              GlobalVariables.dtlPriceOrder[i].totDiscDtl +
              GlobalVariables.dtlPriceOrder[i].totAddDtl3) *
          (GlobalVariables.dtlPriceOrder[i].taxDtl1 / 100));

      GlobalVariables.dtlPriceOrder[i].taxDtlval2 = ((GlobalVariables
                  .dtlPriceOrder[i].totalPrice -
              (GlobalVariables.dtlPriceOrder[i].totalPrice *
                  GlobalVariables.dtlPriceOrder[i].discPDtl /
                  100) +
              GlobalVariables.dtlPriceOrder[i].totAddDtl -
              ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                  GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                  100) +
              GlobalVariables.dtlPriceOrder[i].totAddDtl2 -
              ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl -
                      ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                              (GlobalVariables.dtlPriceOrder[i].totalPrice *
                                  GlobalVariables.dtlPriceOrder[i].discPDtl /
                                  100) +
                              GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                          GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl2) *
                  GlobalVariables.dtlPriceOrder[i].discPDtl3 /
                  100) -
              GlobalVariables.dtlPriceOrder[i].discvDtl -
              GlobalVariables.dtlPriceOrder[i].totDiscDtl +
              GlobalVariables.dtlPriceOrder[i].totAddDtl3) *
          (GlobalVariables.dtlPriceOrder[i].taxDtl2 / 100));

      GlobalVariables.dtlPriceOrder[i].taxDtlval3 = ((((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl -
                      ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                          GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl2 -
                      ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl - ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) * GlobalVariables.dtlPriceOrder[i].discPDtl2 / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl2) *
                          GlobalVariables.dtlPriceOrder[i].discPDtl3 /
                          100) -
                      GlobalVariables.dtlPriceOrder[i].discvDtl -
                      GlobalVariables.dtlPriceOrder[i].totDiscDtl +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl3) +
                  ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl - ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) + GlobalVariables.dtlPriceOrder[i].discPDtl2 / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl2 - ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl - ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) * GlobalVariables.dtlPriceOrder[i].discPDtl2 / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl2) * GlobalVariables.dtlPriceOrder[i].discPDtl3 / 100) - GlobalVariables.dtlPriceOrder[i].discvDtl - GlobalVariables.dtlPriceOrder[i].totDiscDtl + GlobalVariables.dtlPriceOrder[i].totAddDtl3) *
                      (GlobalVariables.dtlPriceOrder[i].taxDtl1 / 100))) +
              (((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl -
                      ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                          GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl2 -
                      ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl - ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) * GlobalVariables.dtlPriceOrder[i].discPDtl2 / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl2) *
                          GlobalVariables.dtlPriceOrder[i].discPDtl3 /
                          100) -
                      GlobalVariables.dtlPriceOrder[i].discvDtl -
                      GlobalVariables.dtlPriceOrder[i].totDiscDtl +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl3) +
                  ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                          (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) +
                          GlobalVariables.dtlPriceOrder[i].totAddDtl -
                          ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) * GlobalVariables.dtlPriceOrder[i].discPDtl2 / 100) +
                          GlobalVariables.dtlPriceOrder[i].totAddDtl2 -
                          ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl - ((GlobalVariables.dtlPriceOrder[i].totalPrice - (GlobalVariables.dtlPriceOrder[i].totalPrice * GlobalVariables.dtlPriceOrder[i].discPDtl / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl) * GlobalVariables.dtlPriceOrder[i].discPDtl2 / 100) + GlobalVariables.dtlPriceOrder[i].totAddDtl2) * GlobalVariables.dtlPriceOrder[i].discPDtl3 / 100) -
                          GlobalVariables.dtlPriceOrder[i].discvDtl -
                          GlobalVariables.dtlPriceOrder[i].totDiscDtl +
                          GlobalVariables.dtlPriceOrder[i].totAddDtl3) *
                      (GlobalVariables.dtlPriceOrder[i].taxDtl1 / 100))))) *
          (GlobalVariables.dtlPriceOrder[i].taxDtl3 / 100));

      GlobalVariables.dtlPriceOrder[i].netPrice =
          GlobalVariables.dtlPriceOrder[i].totalPrice -
              (GlobalVariables.dtlPriceOrder[i].totalPrice *
                  GlobalVariables.dtlPriceOrder[i].discPDtl /
                  100) +
              GlobalVariables.dtlPriceOrder[i].totAddDtl -
              ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                  GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                  100) +
              GlobalVariables.dtlPriceOrder[i].totAddDtl2 -
              ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                      (GlobalVariables.dtlPriceOrder[i].totalPrice *
                          GlobalVariables.dtlPriceOrder[i].discPDtl /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl -
                      ((GlobalVariables.dtlPriceOrder[i].totalPrice -
                              (GlobalVariables.dtlPriceOrder[i].totalPrice *
                                  GlobalVariables.dtlPriceOrder[i].discPDtl /
                                  100) +
                              GlobalVariables.dtlPriceOrder[i].totAddDtl) *
                          GlobalVariables.dtlPriceOrder[i].discPDtl2 /
                          100) +
                      GlobalVariables.dtlPriceOrder[i].totAddDtl2) *
                  GlobalVariables.dtlPriceOrder[i].discPDtl3 /
                  100) -
              GlobalVariables.dtlPriceOrder[i].discvDtl -
              //  GlobalVariables.dtlPriceOrder[i].totDiscDtl +
              GlobalVariables.dtlPriceOrder[i].totAddDtl3 +
              GlobalVariables.dtlPriceOrder[i].taxDtlval1 -
              GlobalVariables.dtlPriceOrder[i].taxDtlval2 +
              GlobalVariables.dtlPriceOrder[i].taxDtlval3;

      netTot += GlobalVariables.dtlPriceOrder[i].totalPrice;
    }
    double totItemDisc = 0;
    for (var i = 0; i < GlobalVariables.dtlPriceOrder.length; i++) {
      GlobalVariables.dtlPriceOrder[i].totDiscDtl =
          ((GlobalVariables.dtlPriceOrder[i].discPDtl * netTot) / 100) +
              GlobalVariables.dtlPriceOrder[i].discvDtl;
      totItemDisc += GlobalVariables.dtlPriceOrder[i].totDiscDtl;
    }
    GlobalVariables.hdrPriceOrder[0].totItemDisc = totItemDisc;
    if (GlobalVariables.hdrPriceOrder.isEmpty) {
      GlobalVariables.hdrPriceOrder.add(PosTblSalesModel(
          serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(18)));
    }
    GlobalVariables.hdrPriceOrder[0].docTotal = netTot;
    GlobalVariables.hdrPriceOrder[0].docNetPrice =
        (netTot - (netTot * GlobalVariables.hdrPriceOrder[0].discP / 100)) -
            totItemDisc;
    int x = GlobalVariables.hdrPriceOrder[0].docNetPrice.toInt();
    int? y = int.tryParse(GlobalVariables.hdrPriceOrder[0].docNetPrice
            .toStringAsFixed(2)
            .split('.')[1]) ??
        0;
    GlobalVariables.hdrPriceOrder[0].tafqeet = tafqit.tafqitNumberWithParts(
        listOfNumberAndParts: [x, y],
        tafqitUnitCode: TafqitUnitCode.egyptianPound)!;
  }
}
