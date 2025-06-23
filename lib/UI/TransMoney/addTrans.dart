// ignore_for_file: unused_field, prefer_final_fields, camel_case_types, use_super_parameters, file_names, avoid_print, non_constant_identifier_names, body_might_complete_normally_nullable, unnecessary_brace_in_string_interps, unused_local_variable

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:pediaPOS/Data/API_Methods/sales_data.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMony.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMonyDtl.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/Globals/globalVariables.dart';
import 'package:pediaPOS/UI/TransMoney/bluetooth.dart';
import 'package:pediaPOS/bluetooth_module/blue_tooth_scanner.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/helpers/Custom_Button.dart';
import 'package:pediaPOS/helpers/Custom_TextFormField.dart';
import 'package:whatsapp_share/whatsapp_share.dart';

import '../../myjob/item_design_begin.dart';
import '../TransMoney/print_pdf.dart';


class addTransScreen extends StatefulWidget {
  const addTransScreen({
    Key? key,
  }) : super(key: key);
  @override
  addTransScreenState createState() => addTransScreenState();
}

enum Place { cash, check, credit }

class addTransScreenState extends State<addTransScreen> {
  var formKey = GlobalKey<FormState>();
  Place? _place;
  bool _cashSelect = true;
  bool _creditselect = false;
  bool _chechSelect = false;

  TextEditingController sheekNumcontroller = TextEditingController();
  TextEditingController bankcontroller = TextEditingController();
  TextEditingController transcontroller = TextEditingController();
  TextEditingController clientnameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController invoiceNumController = TextEditingController();
  TextEditingController commentController = TextEditingController();
  var Api = SalesData();

  void handleSelection(Place? value) {
    setState(() {
      _place = value;
      _creditselect = value == Place.credit;
      _cashSelect = value == Place.cash;
    });
    if (value == Place.cash) {
      setState(() {
        GlobalVariables.hdrCatchReceipt[0].payMethod = 1;
      });
    } else if (value == Place.check) {
      setState(() {
        GlobalVariables.hdrCatchReceipt[0].payMethod = 2;
      });
    } else if (value == Place.credit) {
      setState(() {
        GlobalVariables.hdrCatchReceipt[0].payMethod = 3;
      });
    }

    print("PayMehod=${GlobalVariables.hdrCatchReceipt[0].payMethod}");
  }

  @override
  void initState() {
    super.initState();
    init();
    resetPage();

  }
  void resetPage() {
    sheekNumcontroller.clear();
    bankcontroller.clear();
    transcontroller.clear();
    clientnameController.clear();
    priceController.clear();
    invoiceNumController.clear();
    commentController.clear();



    GlobalVariables.hdrCatchReceipt.clear();
    GlobalVariables.dtlCatchReceipt.clear();
  }  init() async {
    var userID = CacheHelper.getData(key: "User_ID");
    var agents = await SQLiteDbProvider.db.getAgent();
    AgentModel agent = agents[0];
    // GlobalVariables.hdrCatchReceipt[0].payMethod=1;
    var x = await SQLiteDbProvider.db.getMaxCode(11);
    if (GlobalVariables.hdrCatchReceipt.isEmpty) {
      PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
          serialIdSqlite: x,
          payMethod: 1,
          userCreate: userID,
          createDate: DateTime.now().toString(),
          printCount: 0,
          crdAcc: 0,
          cheekDate: DateTime.now().toString(),
          serialID: 0,
          DocDate: DateTime.now().toString(),
          docCase: 0,
          refNo: x.toString());
      GlobalVariables.hdrCatchReceipt.add(hdr1);

      setState(() {
        _place = Place.cash;
      });
    }
    if (GlobalVariables.dtlCatchReceipt.isEmpty) {
      PosTblTransMoneyDtlModel dtl1 = PosTblTransMoneyDtlModel(
        serialId: 0,
        recId: 1,
        AccType: 1,
        serialIdSqlite: x,
        CrDbValue: 0,
        AgentID: agent.agentlID,
        InvType: 1,
      );
      GlobalVariables.dtlCatchReceipt.add(dtl1);
    }

    clientnameController.text = GlobalVariables.dtlCatchReceipt[0].dealerName;
    // transcontroller.text = GlobalVariables.hdrCatchReceipt[0].dealerName;
    sheekNumcontroller.text = GlobalVariables.hdrCatchReceipt[0].cheekNo;
    priceController.text =
        GlobalVariables.dtlCatchReceipt[0].CrDbValue.toString();
    sheekNumcontroller.text = GlobalVariables.hdrCatchReceipt[0].cheekNo;
    // print(GlobalVariables.hdrCatchReceipt[0].cheekNo);
    bankcontroller.text = GlobalVariables.hdrCatchReceipt[0].dealerName;
    invoiceNumController.text =
        GlobalVariables.dtlCatchReceipt[0].InvNo.toString();
    commentController.text = GlobalVariables.hdrCatchReceipt[0].note.toString();
  }

  Future<void> saveData() async {
    try {


      bool isConnected = await InternetConnectionChecker.instance.hasConnection;
      if (isConnected && CacheHelper.getData(key: "ConnectionMode") == true) {
        // Save data to API
        await Api.transInsertMoney(
            GlobalVariables.hdrCatchReceipt,
            GlobalVariables.dtlCatchReceipt);
        print("Data saved to API successfully.");
      }

      // Clear controllers and show success message
      setState(() {
        sheekNumcontroller.clear();
        bankcontroller.clear();
        transcontroller.clear();
        clientnameController.clear();
        priceController.clear();
        invoiceNumController.clear();
        commentController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت العملية بنجاح'),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء حفظ البيانات'),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        leading: IconButton(onPressed: (){
          Navigator.of(context).pop();
        }, icon: Icon(Icons.arrow_back,color: Colors.white,size: 21,)),
        title: const Text(
          " سند قبض",
          style: TextStyle(fontSize: 15,color: Colors.white,fontWeight: FontWeight.w500,fontFamily: "alex"),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                SizedBox(height: 20,),

                Image.asset('assets/images/spending.png',width: 55,height: 55,),

                const SizedBox(
                  height: 30,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text(
                      ' بطاقة',
                      style: TextStyle(fontSize: 14.5,fontWeight: FontWeight.w400,color: Color(0xff415769),fontFamily: "alex"),
                    ),

                    Radio(
                        activeColor: Colors.blue,
                        value: Place.credit,
                        groupValue: _place,
                        onChanged: handleSelection),
                    const Text(
                      ' شيك و تحويل',
                      style: TextStyle(fontSize: 14.5,fontWeight: FontWeight.w400,color: Color(0xff415769),fontFamily: "alex"),
                    ),
                    Radio(
                        activeColor: Colors.blue,
                        value: Place.check,
                        groupValue: _place,
                        onChanged: handleSelection),
                    const Text(
                      'نقدي',
                      style: TextStyle(fontSize: 14.5,fontWeight: FontWeight.w400,color: Color(0xff415769),fontFamily: "alex"),
                    ),
                    Radio(
                      activeColor: Colors.blue,
                      value: Place.cash,
                      groupValue: _place,
                      onChanged: handleSelection,
                    ),

                  ],
                ),
                const SizedBox(
                  height: 15,
                ),
                (_cashSelect || _creditselect)
                    ? Container()
                    : Column(
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: TextFormField(
                        style: TextStyle(fontSize: 14),
                        controller: sheekNumcontroller,
                        onChanged: (value) {
                          sheekNumcontroller.text = value;
                          GlobalVariables.hdrCatchReceipt[0].cheekNo =
                              value;
                        },
                        decoration: InputDecoration(
                          hintText: "رقم الشيك",
                          labelStyle: TextStyle(color: Colors.white),
                          suffixIcon: Icon(Icons.rate_review_outlined,color: Colors.black54),
                          hintStyle: TextStyle(fontSize: 14,color: Colors.black54),
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
                          ),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                          ),
                          isCollapsed: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 10),

                        ),
                      ),),
                    const SizedBox(
                      height: 20,
                    ),
                    TypeAheadField<PosTblDealersModel>(
                      hideOnEmpty: true,
                      hideOnSelect: true,
                      hideWithKeyboard: true,
                      hideOnUnfocus: true,
                      controller: bankcontroller,
                      suggestionsCallback: (pattern) async {
                        if (pattern.length > 1) {
                          return await SQLiteDbProvider.db
                              .getBankByName(pattern);
                        } else {
                          return [];
                        }
                      },
                      builder: (context, controller, focusNode) {
                        return Directionality(
                          textDirection: TextDirection.rtl,
                          child: TextFormField(
                            style: TextStyle(fontSize: 14),
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            onFieldSubmitted: (value) {},
                            controller: controller,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "برجاء إدخال اسم البنك";
                              } else {
                                return null;
                              }
                            },
                            focusNode: focusNode,
                            autofocus: false,
                            decoration: const InputDecoration(
                              hintText: "اسم البنك",
                              labelStyle: TextStyle(color: Colors.white),
                              suffixIcon: Icon(Icons.food_bank_outlined,color: Colors.black54),
                              hintStyle: TextStyle(fontSize: 14,color: Colors.black54),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
                              ),
                              focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                              ),
                              isCollapsed: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 10),

                            ),
                          ),
                        );
                      },
                      //   **************
                      itemBuilder: (context, dealer) {
                        final x = dealer;
                        return ListTile(
                          title: Text("${x.dealerName}  "),
                        );
                      },
                      onSelected: (dealer) async {
                        setState(() {
                          // PriceSaleIdOfDealerSelected = dealer.salPriceID;
                          // print(
                          //     "PriceSaleIdOfDealerSelected=$PriceSaleIdOfDealerSelected");
                          bankcontroller.text = dealer.dealerName;
                          GlobalVariables.hdrCatchReceipt[0].dealerId =
                              dealer.dealerID;
                          GlobalVariables.hdrCatchReceipt[0].dealerName =
                              dealer.dealerName;
                          GlobalVariables.hdrCatchReceipt[0].dbAcc =
                              dealer.glRefID;
                          GlobalVariables.hdrCatchReceipt[0].cheekNo =
                              sheekNumcontroller.text;

                          // GlobalVariables.dtlCatchReceipt[0].DealerID =
                          //     dealer.dealerID;
                          // GlobalVariables.dtlCatchReceipt[0].dealerName =
                          //     dealer.dealerName;
                          // GlobalVariables.dtlCatchReceipt[0].AccId =
                          //     dealer.glRefID;
                          // GlobalVariables.dtlCatchReceipt[0].CrDbValue= double.tryParse(priceController.text);
                          // GlobalVariables.dtlCatchReceipt[0].InvNo=invoiceNumController.text;

                          // if (_place == Place.cash) {
                          //   GlobalVariables.hdrCatchReceipt[0].payMethod =
                          //       1;
                          // } else if (_place == Place.credit) {
                          //   GlobalVariables.hdrCatchReceipt[0].payMethod =
                          //       3;
                          // } else if (_place == Place.check) {
                          //   GlobalVariables.hdrCatchReceipt[0].payMethod =
                          //       2;
                          // }
                          // FocusScope.of(context).unfocus();
                          // GlobalVariables.hdr[0].dealerId = dealer.dealerID;
                          // GlobalVariables.hdr[0].dealerIDSqlite =
                          //     dealer.dealerIDSqlite;
                          // GlobalVariables.hdr[0].dealerName =
                          //     dealer.dealerName;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                TypeAheadField<PosTblDealersModel>(
                  hideOnEmpty: true,
                  hideOnSelect: true,
                  hideWithKeyboard: true,
                  hideOnUnfocus: true,
                  controller: clientnameController,
                  suggestionsCallback: (pattern) async {
                    if (pattern.length > 1) {
                      return await SQLiteDbProvider.db.getDealerByName(pattern);
                    } else {
                      return [];
                    }
                  },
                  builder: (context, controller, focusNode) {
                    return Directionality(
                      textDirection: TextDirection.rtl,
                      child: TextFormField(
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        controller: controller,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "برجاء ادخال اسم العميل";
                          } else {
                            return null;
                          }
                        },
                        focusNode: focusNode,
                        autofocus: false,
                        style: TextStyle(fontSize: 14,fontFamily: "alex"),

                        decoration: const InputDecoration(
                          hintText: "اسم العميل",
                          labelStyle: TextStyle(color: Colors.white),
                          suffixIcon: Icon(Icons.person_add_alt_1_outlined,color: Colors.black54),
                          hintStyle: TextStyle(fontSize: 14,color: Colors.black54,fontFamily: "alex"),
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
                          ),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                          ),
                          isCollapsed: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 10),
                        ),
                      ),
                    );
                  },
                  //   **************
                  itemBuilder: (context, dealer) {
                    final x = dealer;
                    return ListTile(
                      title: Text("${x.dealerName}  "),
                    );
                  },
                  onSelected: (dealer) async {
                    setState(() {
                      // PriceSaleIdOfDealerSelected = dealer.salPriceID;
                      // print(
                      //     "PriceSaleIdOfDealerSelected=$PriceSaleIdOfDealerSelected");
                      clientnameController.text = dealer.dealerName;
                      GlobalVariables.dtlCatchReceipt[0].DealerID =
                          dealer.dealerID;
                      GlobalVariables.dtlCatchReceipt[0].dealerName =
                          dealer.dealerName;
                      GlobalVariables.dtlCatchReceipt[0].AccId = dealer.glRefID;
                      // GlobalVariables.dtlCatchReceipt[0].CrDbValue =
                      //     double.tryParse(priceController.text);
                      // print(GlobalVariables.dtlCatchReceipt[0].CrDbValue);

                      // if (_place == Place.cash) {
                      //   GlobalVariables.hdrCatchReceipt[0].payMethod = 1;
                      // } else if (_place == Place.credit) {
                      //   GlobalVariables.hdrCatchReceipt[0].payMethod = 3;
                      // } else if (_place == Place.check) {
                      //   GlobalVariables.hdrCatchReceipt[0].payMethod = 2;
                      // }
                      // FocusScope.of(context).unfocus();
                      // GlobalVariables.hdr[0].dealerId = dealer.dealerID;
                      // GlobalVariables.hdr[0].dealerIDSqlite =
                      //     dealer.dealerIDSqlite;
                      // GlobalVariables.hdr[0].dealerName =
                      //     dealer.dealerName;
                    });
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextFormField(
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: 14,fontFamily: "alex"),

                    decoration: InputDecoration(
                      prefixText: 'المبلغ',

                      suffixIcon: Icon(Icons.attach_money_outlined,color: Colors.black54),
                      prefixStyle: TextStyle(fontSize: 14,color: Colors.black54,fontFamily: "alex"),
                      enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
                      ),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                      ),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 10),
                    ),
                    onChanged: (value) {
                      setState(() {
                        print(value);
                        priceController.text = value;
                        GlobalVariables.dtlCatchReceipt[0].CrDbValue =
                            double.tryParse(value);
                        GlobalVariables.hdrCatchReceipt[0].totValue =
                            double.tryParse(value);
                        print(GlobalVariables.dtlCatchReceipt[0].CrDbValue);
                        print("///////////////////////");
                        print(GlobalVariables.hdrCatchReceipt[0].totValue);                        print(GlobalVariables.hdrCatchReceipt[0].totValue);

                      });
                      // ScaffoldMessenger.of(context).showSnackBar(
                      //   SnackBar(content: Text('Saved value: $_savedValue')),
                      // );
                    },
                    controller: priceController,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextFormField(
                    style: TextStyle(fontSize: 14,fontFamily: "alex"),
                    decoration: InputDecoration(
                      hintText: 'رقم الفاتورة',

                      suffixIcon: Icon(Icons.receipt_long,color: Colors.black54),
                      hintStyle: TextStyle(fontSize: 14,color: Colors.black54),
                      enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
                      ),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                      ),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 10),
                    ),
                    controller: invoiceNumController,
                    onChanged: (value) {
                      setState(() {
                        invoiceNumController.text = value;
                        GlobalVariables.dtlCatchReceipt[0].InvNo = value;
                      });
                    },


                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextFormField(
                    style: TextStyle(fontSize: 14,fontFamily: "alex"),

                    decoration: InputDecoration(
                      hintText: 'ملاحظات',

                      suffixIcon: Icon(Icons.rate_review_outlined,color: Colors.black54),
                      hintStyle: TextStyle(fontSize: 14,color: Colors.black54,fontFamily: "alex"),
                      enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
                      ),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                      ),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 10),
                    ),
                    controller: commentController,
                    onChanged: (value) {
                      setState(() {
                        GlobalVariables.hdrCatchReceipt[0].note = value;
                        commentController.text = value;
                      });
                    },

                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                CustomButon(
                  onTap: () async {
                    if (formKey.currentState?.validate() ?? false) {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext context) {
                          return const Center(
                            child: CircularProgressIndicator(backgroundColor: Colors.red),
                          );
                        },
                      );
                      var checker_Connection_Mode = CacheHelper.getData(key: "ConnectionMode");
                      print(
                          "checker_Connection_Mode_Value=====$checker_Connection_Mode");
                      print(
                          "=======${GlobalVariables.dtlCatchReceipt[0].CrDbValue}");
                      print(
                          "=======${GlobalVariables.dtlCatchReceipt[0].dealerName}");
                      print(
                          "=======${GlobalVariables.dtlCatchReceipt[0].InvPay}");

                      print(
                          "=======${GlobalVariables.dtlCatchReceipt[0].InvRest}");
                      //    print("Value Of Result = $result");

                      bool isConnected = await InternetConnectionChecker.instance.hasConnection;
                      if(isConnected == true && checker_Connection_Mode == true){

                        //======================================//
                        try {
                          await Api.transInsertMoney(
                              GlobalVariables.hdrCatchReceipt,
                              GlobalVariables.dtlCatchReceipt);
                          await SQLiteDbProvider.db
                              .reduceBalanceToDealerBalanceById(
                              GlobalVariables.dtlCatchReceipt[0].DealerID!,
                              GlobalVariables.hdrCatchReceipt[0].totValue!);
                          // GlobalVariables.hdrCatchReceipt.clear();
                          // GlobalVariables.dtlCatchReceipt.clear();
                          var userID = CacheHelper.getData(key: "User_ID");
                          var agents = await SQLiteDbProvider.db.getAgent();
                          AgentModel agent = agents[0];
                          var x = await SQLiteDbProvider.db.getMaxCode(11);
                          if (GlobalVariables.hdrCatchReceipt.isEmpty) {
                            PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
                                serialIdSqlite: x,
                                payMethod: 1,
                                userCreate: userID,
                                createDate: DateTime.now().toString(),
                                printCount: 0,
                                crdAcc: 0,
                                cheekDate: DateTime.now().toString(),
                                serialID: 0,
                                DocDate: DateTime.now().toString(),
                                docCase: 0,
                                refNo: x.toString());
                            GlobalVariables.hdrCatchReceipt.add(hdr1);
                          }
                          if (GlobalVariables.dtlCatchReceipt.isEmpty) {
                            PosTblTransMoneyDtlModel dtl1 =
                            PosTblTransMoneyDtlModel(
                              serialId: 0,
                              recId: 1,
                              AccType: 1,
                              serialIdSqlite: x,
                              CrDbValue: 0,
                              AgentID: agent.agentlID,
                              InvType: 1,
                            );
                            GlobalVariables.dtlCatchReceipt.add(dtl1);
                          }
                          sheekNumcontroller.clear();
                          bankcontroller.clear();
                          transcontroller.clear();
                          clientnameController.clear();
                          priceController.clear();
                          invoiceNumController.clear();
                          commentController.clear();
                          Navigator.of(context, rootNavigator: true).pop();

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تمت العملية بنجاح'),
                              duration: Duration(seconds: 4),
                              backgroundColor: Colors.green,
                              // action: SnackBarAction(
                              //   label: 'Undo',
                              //   onPressed: () {
                              //     // Code to execute.
                              //   },
                              // ),
                            ),
                          );
                          print('////////////////////////////////////////////////');
                          print(
                              "PayMethodValue==${GlobalVariables.hdrCatchReceipt[0].payMethod}");
                          print(
                              "PayMethodValue==${GlobalVariables.hdrCatchReceipt[0].payMethod}");  print(
                              "PayMethodValue==${GlobalVariables.hdrCatchReceipt[0].payMethod}");
                          print(
                              "PayMethodValue==${GlobalVariables.dtlCatchReceipt[0].dealerName}");
                          print(
                              "PayMethodValue==${GlobalVariables.dtlCatchReceipt[0].InvPay}");print(
                              "PayMethodValue==${GlobalVariables.dtlCatchReceipt[0].InvRest}");
                          print('////////////////////////////////////////////////');

                          showDialog(
                            context: context,
                            builder: (BuildContext context) => saveInvoiceDialog(
                              Type: 1,
                              context: context,
                              printEvent: () async {
                                Navigator.push(context, MaterialPageRoute(builder: (context) {
                                  return BluetoothScreen33();
                                }));
                              },
                              whatsEvent: () async {
                                File file = await generatePdfAndsendtowhatsappp(
                                  DataOfDtl: GlobalVariables.dtlCatchReceipt,
                                  DataOfHdr: GlobalVariables.hdrCatchReceipt,

                                );
                                await WhatsappShare.isInstalled(package: Package.whatsapp).then((val) async {
                                  await WhatsappShare.shareFile(
                                    phone: '25',
                                    filePath: [file.path],
                                  ).catchError((error) {});
                                });
                                var userID = CacheHelper.getData(key: "User_ID");
                                var agents = await SQLiteDbProvider.db.getAgent();
                                AgentModel agent = agents[0];
                                var x = await SQLiteDbProvider.db.getMaxCode(11);
                                // GlobalVariables.hdrCatchReceipt.clear();
                                // GlobalVariables.dtlCatchReceipt.clear();
                                PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
                                  serialIdSqlite: x,
                                  payMethod: 1,
                                  userCreate: userID,
                                  createDate: DateTime.now().toString(),
                                  printCount: 0,
                                  crdAcc: 0,
                                  cheekDate: DateTime.now().toString(),
                                  serialID: 0,
                                  DocDate: DateTime.now().toString(),
                                  docCase: 0,
                                  refNo: x.toString(),
                                );
                                GlobalVariables.hdrCatchReceipt.add(hdr1);
                                PosTblTransMoneyDtlModel dtl1 = PosTblTransMoneyDtlModel(
                                  serialId: 0,
                                  recId: 1,
                                  AccType: 1,
                                  serialIdSqlite: x,
                                  CrDbValue: 0,
                                  AgentID: agent.agentlID,
                                  InvType: 1,
                                );
                                GlobalVariables.dtlCatchReceipt.add(dtl1);
                                Navigator.pop(context);
                              },
                              finishEvent: () async {
                                var userID = CacheHelper.getData(key: "User_ID");
                                var agents = await SQLiteDbProvider.db.getAgent();
                                AgentModel agent = agents[0];
                                var x = await SQLiteDbProvider.db.getMaxCode(11);
                                // GlobalVariables.hdrCatchReceipt.clear();
                                // GlobalVariables.dtlCatchReceipt.clear();
                                PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
                                  serialIdSqlite: x,
                                  payMethod: 1,
                                  userCreate: userID,
                                  createDate: DateTime.now().toString(),
                                  printCount: 0,
                                  crdAcc: 0,
                                  cheekDate: DateTime.now().toString(),
                                  serialID: 0,
                                  DocDate: DateTime.now().toString(),
                                  docCase: 0,
                                  refNo: x.toString(),
                                );
                                GlobalVariables.hdrCatchReceipt.add(hdr1);
                                PosTblTransMoneyDtlModel dtl1 = PosTblTransMoneyDtlModel(
                                  serialId: 0,
                                  recId: 1,
                                  AccType: 1,
                                  serialIdSqlite: x,
                                  CrDbValue: 0,
                                  AgentID: agent.agentlID,
                                  InvType: 1,
                                );
                                GlobalVariables.dtlCatchReceipt.add(dtl1);
                                Navigator.pop(context);
                              },
                              invoiceNum: GlobalVariables.hdrCatchReceipt[0].serialIdSqlite.toString(),
                            ),
                          );
                        } catch (e) {
                          const SnackBar(
                            content: Text('لم تتم العملية'),
                            duration: Duration(seconds: 4),
                            backgroundColor: Colors.red,
                            // action: SnackBarAction(
                            //   label: 'Undo',
                            //   onPressed: () {
                            //     // Code to execute.
                            //   },
                            // ),
                          );
                        }

                        //======================================//
                        print("Value Of Result = $isConnected");
                      } else {
                        try {
                          int? result = await SQLiteDbProvider.db
                              .saveCatchReceipt(
                              hdr: GlobalVariables.hdrCatchReceipt[0],
                              dtl: GlobalVariables.dtlCatchReceipt[0]);
                          await SQLiteDbProvider.db
                              .reduceBalanceToDealerBalanceById(
                              GlobalVariables.dtlCatchReceipt[0].DealerID,
                              GlobalVariables.hdrCatchReceipt[0].totValue!);
                          // GlobalVariables.hdrCatchReceipt.clear();
                          // GlobalVariables.dtlCatchReceipt.clear();
                          var userID = CacheHelper.getData(key: "User_ID");
                          var agents = await SQLiteDbProvider.db.getAgent();
                          AgentModel agent = agents[0];
                          var x = await SQLiteDbProvider.db.getMaxCode(11);
                          if (GlobalVariables.hdrCatchReceipt.isEmpty) {
                            PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
                                serialIdSqlite: x,
                                payMethod: 1,
                                userCreate: userID,
                                createDate: DateTime.now().toString(),
                                printCount: 0,
                                crdAcc: 0,
                                cheekDate: DateTime.now().toString(),
                                serialID: 0,
                                DocDate: DateTime.now().toString(),
                                docCase: 0,
                                refNo: x.toString());
                            GlobalVariables.hdrCatchReceipt.add(hdr1);
                          }
                          if (GlobalVariables.dtlCatchReceipt.isEmpty) {
                            PosTblTransMoneyDtlModel dtl1 =
                            PosTblTransMoneyDtlModel(
                              serialId: 0,
                              recId: 1,
                              AccType: 1,
                              serialIdSqlite: x,
                              CrDbValue: 0,
                              AgentID: agent.agentlID,
                              InvType: 1,
                            );
                            GlobalVariables.dtlCatchReceipt.add(dtl1);
                          }
                          sheekNumcontroller.clear();
                          bankcontroller.clear();
                          transcontroller.clear();
                          clientnameController.clear();
                          priceController.clear();
                          invoiceNumController.clear();
                          commentController.clear();
                          Navigator.of(context, rootNavigator: true).pop();

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تمت العميل بنجاح'),
                              duration: Duration(seconds: 4),
                              backgroundColor: Colors.green,
                              // action: SnackBarAction(
                              //   label: 'Undo',
                              //   onPressed: () {
                              //     // Code to execute.
                              //   },
                              // ),
                            ),
                          );
                          print('////////////////////////////////////////////////');

                          print(
                              "PayMethodValue==${GlobalVariables.hdrCatchReceipt[0].payMethod}");
                          print(
                              "PayMethodValue==${GlobalVariables.hdrCatchReceipt[0].payMethod}");  print(
                              "PayMethodValue==${GlobalVariables.hdrCatchReceipt[0].payMethod}");
                          print(
                              "PayMethodValue==${GlobalVariables.dtlCatchReceipt[0].dealerName}");
                          print(
                              "PayMethodValue==${GlobalVariables.dtlCatchReceipt[0].InvPay}");print(
                              "PayMethodValue==${GlobalVariables.dtlCatchReceipt[0].InvRest}");
                          print('////////////////////////////////////////////////');

                          showDialog(
                            context: context,
                            builder: (BuildContext context) => saveInvoiceDialog(
                              Type: 1,
                              context: context,
                              printEvent: () async {
                                Navigator.push(context, MaterialPageRoute(builder: (context) {
                                  return BluetoothScreen33();
                                }));
                              },
                              whatsEvent: () async {
                                File file = await generatePdfAndsendtowhatsappp(
                                  DataOfDtl: GlobalVariables.dtlCatchReceipt,
                                  DataOfHdr: GlobalVariables.hdrCatchReceipt,
                                );
                                await WhatsappShare.isInstalled(package: Package.whatsapp).then((val) async {
                                  await WhatsappShare.shareFile(
                                    phone: '25',
                                    filePath: [file.path],
                                  ).catchError((error) {});
                                });
                                var userID = CacheHelper.getData(key: "User_ID");
                                var agents = await SQLiteDbProvider.db.getAgent();
                                AgentModel agent = agents[0];
                                var x = await SQLiteDbProvider.db.getMaxCode(11);
                                // GlobalVariables.hdrCatchReceipt.clear();
                                // GlobalVariables.dtlCatchReceipt.clear();
                                PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
                                  serialIdSqlite: x,
                                  payMethod: 1,
                                  userCreate: userID,
                                  createDate: DateTime.now().toString(),
                                  printCount: 0,
                                  crdAcc: 0,
                                  cheekDate: DateTime.now().toString(),
                                  serialID: 0,
                                  DocDate: DateTime.now().toString(),
                                  docCase: 0,
                                  refNo: x.toString(),
                                );
                                GlobalVariables.hdrCatchReceipt.add(hdr1);
                                PosTblTransMoneyDtlModel dtl1 = PosTblTransMoneyDtlModel(
                                  serialId: 0,
                                  recId: 1,
                                  AccType: 1,
                                  serialIdSqlite: x,
                                  CrDbValue: 0,
                                  AgentID: agent.agentlID,
                                  InvType: 1,
                                );
                                GlobalVariables.dtlCatchReceipt.add(dtl1);
                                Navigator.pop(context);
                              },
                              finishEvent: () async {
                                var userID = CacheHelper.getData(key: "User_ID");
                                var agents = await SQLiteDbProvider.db.getAgent();
                                AgentModel agent = agents[0];
                                var x = await SQLiteDbProvider.db.getMaxCode(11);
                                // GlobalVariables.hdrCatchReceipt.clear();
                                // GlobalVariables.dtlCatchReceipt.clear();
                                PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
                                  serialIdSqlite: x,
                                  payMethod: 1,
                                  userCreate: userID,
                                  createDate: DateTime.now().toString(),
                                  printCount: 0,
                                  crdAcc: 0,
                                  cheekDate: DateTime.now().toString(),
                                  serialID: 0,
                                  DocDate: DateTime.now().toString(),
                                  docCase: 0,
                                  refNo: x.toString(),
                                );
                                GlobalVariables.hdrCatchReceipt.add(hdr1);
                                PosTblTransMoneyDtlModel dtl1 = PosTblTransMoneyDtlModel(
                                  serialId: 0,
                                  recId: 1,
                                  AccType: 1,
                                  serialIdSqlite: x,
                                  CrDbValue: 0,
                                  AgentID: agent.agentlID,
                                  InvType: 1,
                                );
                                GlobalVariables.dtlCatchReceipt.add(dtl1);
                                Navigator.pop(context);
                              },
                              invoiceNum: GlobalVariables.hdrCatchReceipt[0].serialIdSqlite.toString(),
                            ),
                          );

                          //   print(result);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('لم تتم العملية'),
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
                          print(e);
                        }
                      }
                    }

                  },
                  Height: 45,
                  text: " حفظ ",

                ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
