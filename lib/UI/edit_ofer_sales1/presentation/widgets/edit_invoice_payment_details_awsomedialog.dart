import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:pediaPOS/Data/API_Methods/sales_data.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/Globals/GlobalVariables.dart';
import 'package:pediaPOS/UI/Pdf/New_GeneratePdf.dart';
import 'package:pediaPOS/bluetooth_module/blue_tooth_scanner.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/myjob/item_design_begin.dart';
import 'package:tafqit/tafqit.dart';
import 'package:whatsapp_share/whatsapp_share.dart';



class Payment extends StatefulWidget{
  const Payment({super.key});

  @override
  State<StatefulWidget> createState() {
    return PaymentState();
  }


}
enum PayKind { cash, agel, visa }

class PaymentState extends State<Payment>{
  var Api = SalesData();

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
  late int selectedPayKind;
  PayKind? _payKind;
  bool? paykindchecker;
  var tafqit = Tafqit();


  double netTot = 0;
  Future<void> calc() async {
    GlobalVariables.hdr[0].qnt = 0;
    netTot = 0;
    for (var i = 0; i < GlobalVariables.dtl.length; i++) {
      GlobalVariables.dtl[i].recId = i + 1;
      GlobalVariables.hdr[0].qnt += GlobalVariables.dtl[i].quantity;
      GlobalVariables.dtl[i].totalCost = GlobalVariables.dtl[i].itemCost *
          GlobalVariables.dtl[i].quantity *
          GlobalVariables.dtl[i].convParm;
      GlobalVariables.dtl[i].totalPrice =
          GlobalVariables.dtl[i].itemPrice * GlobalVariables.dtl[i].quantity;
      GlobalVariables.dtl[i].taxDtlval1 = ((GlobalVariables.dtl[i].totalPrice -
          (GlobalVariables.dtl[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice *
                      GlobalVariables.dtl[i].discPDtl /
                      100) +
                  GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3) *
          (GlobalVariables.dtl[i].taxDtl1 / 100));

      GlobalVariables.dtl[i].taxDtlval2 = ((GlobalVariables.dtl[i].totalPrice -
          (GlobalVariables.dtl[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice *
                      GlobalVariables.dtl[i].discPDtl /
                      100) +
                  GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3) *
          (GlobalVariables.dtl[i].taxDtl2 / 100));

      GlobalVariables.dtl[i].taxDtlval3 = ((((GlobalVariables.dtl[i].totalPrice -
          (GlobalVariables.dtl[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3) +
          ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) + GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2 - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) * GlobalVariables.dtl[i].discPDtl3 / 100) - GlobalVariables.dtl[i].discvDtl - GlobalVariables.dtl[i].totDiscDtl + GlobalVariables.dtl[i].totAddDtl3) *
              (GlobalVariables.dtl[i].taxDtl1 / 100))) +
          (((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2 -
              ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) *
                  GlobalVariables.dtl[i].discPDtl3 /
                  100) -
              GlobalVariables.dtl[i].discvDtl -
              GlobalVariables.dtl[i].totDiscDtl +
              GlobalVariables.dtl[i].totAddDtl3) +
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) +
                  GlobalVariables.dtl[i].totAddDtl -
                  ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) +
                  GlobalVariables.dtl[i].totAddDtl2 -
                  ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl - ((GlobalVariables.dtl[i].totalPrice - (GlobalVariables.dtl[i].totalPrice * GlobalVariables.dtl[i].discPDtl / 100) + GlobalVariables.dtl[i].totAddDtl) * GlobalVariables.dtl[i].discPDtl2 / 100) + GlobalVariables.dtl[i].totAddDtl2) * GlobalVariables.dtl[i].discPDtl3 / 100) -
                  GlobalVariables.dtl[i].discvDtl -
                  GlobalVariables.dtl[i].totDiscDtl +
                  GlobalVariables.dtl[i].totAddDtl3) *
                  (GlobalVariables.dtl[i].taxDtl1 / 100))))) *
          (GlobalVariables.dtl[i].taxDtl3 / 100));

      GlobalVariables.dtl[i].netPrice = GlobalVariables.dtl[i].totalPrice -
          (GlobalVariables.dtl[i].totalPrice *
              GlobalVariables.dtl[i].discPDtl /
              100) +
          GlobalVariables.dtl[i].totAddDtl -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl) *
              GlobalVariables.dtl[i].discPDtl2 /
              100) +
          GlobalVariables.dtl[i].totAddDtl2 -
          ((GlobalVariables.dtl[i].totalPrice -
              (GlobalVariables.dtl[i].totalPrice *
                  GlobalVariables.dtl[i].discPDtl /
                  100) +
              GlobalVariables.dtl[i].totAddDtl -
              ((GlobalVariables.dtl[i].totalPrice -
                  (GlobalVariables.dtl[i].totalPrice *
                      GlobalVariables.dtl[i].discPDtl /
                      100) +
                  GlobalVariables.dtl[i].totAddDtl) *
                  GlobalVariables.dtl[i].discPDtl2 /
                  100) +
              GlobalVariables.dtl[i].totAddDtl2) *
              GlobalVariables.dtl[i].discPDtl3 /
              100) -
          GlobalVariables.dtl[i].discvDtl -
          //  GlobalVariables.dtl[i].totDiscDtl +
          GlobalVariables.dtl[i].totAddDtl3 +
          GlobalVariables.dtl[i].taxDtlval1 -
          GlobalVariables.dtl[i].taxDtlval2 +
          GlobalVariables.dtl[i].taxDtlval3;

      netTot += GlobalVariables.dtl[i].totalPrice;
    }
    double totItemDisc = 0;
    for (var i = 0; i < GlobalVariables.dtl.length; i++) {
      GlobalVariables.dtl[i].totDiscDtl =
          ((GlobalVariables.dtl[i].discPDtl * netTot) / 100) +
              GlobalVariables.dtl[i].discvDtl;
      totItemDisc += GlobalVariables.dtl[i].totDiscDtl;
    }
    GlobalVariables.hdr[0].totItemDisc = totItemDisc;
    if (GlobalVariables.hdr.isEmpty) {
      GlobalVariables.hdr.add(PosTblSalesModel(
          serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(2)));
    }
    GlobalVariables.hdr[0].docTotal = netTot;
    GlobalVariables.hdr[0].docNetPrice =
        (netTot - (netTot * GlobalVariables.hdr[0].discP / 100)) - totItemDisc;
    int x = GlobalVariables.hdr[0].docNetPrice.toInt();
    int? y = int.tryParse(GlobalVariables.hdr[0].docNetPrice
        .toStringAsFixed(2)
        .split('.')[1]) ??
        0;
    GlobalVariables.hdr[0].tafqeet = tafqit.tafqitNumberWithParts(
        listOfNumberAndParts: [x, y],
        tafqitUnitCode: TafqitUnitCode.egyptianPound)!;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: getGestureHdr(
        const Icon(
          Icons.attach_money,
          size: 35,
          color: Color(0xff415769),
        ),
      ),
    );
  }


  Widget getGestureHdr(Widget x) {
    return GestureDetector(
      onTap: () async {
        if (GlobalVariables.hdr.isEmpty) {
          PosTblSalesModel hdr1 = PosTblSalesModel(
              serialIdSqlite: await SQLiteDbProvider.db.getMaxCode(2));
          GlobalVariables.hdr.add(hdr1);
        }
        PosTblSalesModel hdr = GlobalVariables.hdr[0];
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[

                              const Text(
                                ' بطاقة',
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
                                        GlobalVariables.hdr[0].payKind = 5;
                                        selectedPayKind = 5;
                                        print(
                                            "PayKind Value :  ${GlobalVariables.hdr[0].payKind}");
                                      },
                                    );
                                  },
                                ),
                              ),
                              const Text(
                                'أجل',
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
                                        GlobalVariables.hdr[0].payKind = 2;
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
                                      GlobalVariables.hdr[0].payKind = 1;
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
                              padding: EdgeInsets.only(top: 10,bottom: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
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
                                          GlobalVariables.hdr[0].docTotal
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
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text(
                                      textDirection: TextDirection.rtl,
                                      "الخصم",style: TextStyle(fontFamily: "alex",fontSize: 13),),
                                    const SizedBox(
                                      height: 12.0,
                                    ),

                                    Container(
                                      child: Focus(
                                        child: TextField(
                                          controller: controlerDisc,
                                          textDirection: TextDirection.rtl,
                                          showCursor: false,
                                          style: TextStyle(fontFamily: "alex",fontSize: 13),
                                          keyboardType: TextInputType.number,
                                          onTap: () => controlerDisc.selection =
                                              TextSelection(
                                                  baseOffset: 0,
                                                  extentOffset: controlerDisc
                                                      .value.text.length),
                                          onChanged: (text) {
                                            setState(() {
                                              GlobalVariables.hdr[0].discP =
                                                  double.parse(text);
                                            });
                                          },
                                          decoration: InputDecoration(
                                              prefixIcon: Icon(Icons.percent),
                                              isCollapsed: true,
                                              contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                textDirection: TextDirection.rtl,
                                children: [
                                  const Text(
                                    textDirection: TextDirection.rtl,
                                    "المدفوع",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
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
                                          contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                                          isCollapsed: true,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                textDirection: TextDirection.rtl,
                                children: [
                                  const Text(
                                    textDirection: TextDirection.rtl,
                                    "الباقي",style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                                  const SizedBox(
                                    height: 12.0,
                                  ),
                                  Container(
                                      height: 45,
                                      width: double.infinity,
                                      padding:
                                      const EdgeInsets.symmetric(vertical: 10,horizontal: 5),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.black54,width: 0.5),
                                        borderRadius: const BorderRadius
                                            .all(Radius.circular(
                                            5.0) //                 <--- border radius here
                                        ),
                                      ),
                                      child: Text(
                                          textDirection:
                                          TextDirection.rtl,
                                          (GlobalVariables.hdr[0]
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
                                builder: (context, controller, focusNode) {
                                  return SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text('اسم العميل',style: TextStyle(fontSize: 13,fontFamily: "alex"),),
                                          SizedBox(height: 12,),
                                          TextFormField(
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
                                    GlobalVariables.hdr[0].dealerId =
                                        dealer.dealerID;
                                    GlobalVariables.hdr[0].dealerIDSqlite =
                                        dealer.dealerIDSqlite;
                                    GlobalVariables.hdr[0].dealerName =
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                textDirection: TextDirection.rtl,
                                children: [
                                  const Text(
                                      textDirection: TextDirection.rtl,
                                      "ملاحظات",style: TextStyle(fontSize: 13,fontFamily: "alex")),
                                  const SizedBox(
                                    height: 12.0,
                                  ),
                                  TextFormField(
                                    controller: controlerHdrNote,
                                    textDirection: TextDirection.rtl,
                                    decoration: InputDecoration(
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
                          GlobalVariables.hdr[0].discP =
                              double.parse(controlerDisc.text);
                          GlobalVariables.hdr[0].monyCash =
                              double.parse(controlerPaid.text);
                          GlobalVariables.hdr[0].note =
                              controlerHdrNote.text;
                          GlobalVariables.hdr[0].payKind = selectedPayKind;
                          GlobalVariables.hdr[0].payKind;

                          calc();
                        });
                        var a = await SQLiteDbProvider.db.readTableData(
                            "SELECT * FROM SC_TblItemStocks");
                        print(a);

                        Navigator.of(context).pop();
                      },
                      child: const Text('متابعة',style: TextStyle(color: Colors.white,fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w400)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xff5D8AA8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)
                          )
                      ),
                      onPressed: () async {
                        if (GlobalVariables.hdr.isNotEmpty &&
                            GlobalVariables.dtl.isNotEmpty &&
                            GlobalVariables.hdr[0].dealerId != null) {
                          setState(() {
                            GlobalVariables.hdr[0].docTotal =
                                double.parse(controlerTotal.text);
                            GlobalVariables.hdr[0].discP =
                                double.parse(controlerDisc.text);
                            GlobalVariables.hdr[0].monyCash =
                                double.parse(controlerPaid.text);
                            GlobalVariables.hdr[0].note =
                                controlerHdrNote.text;
                            calc();
                          });

                          var checker_Connection_Mode =
                          CacheHelper.getData(key: "ConnectionMode");


                          bool result = await InternetConnectionChecker.instance
                              .hasConnection;
                          if (result == true &&
                              checker_Connection_Mode == true) {
                            print(
                                "checker_Connection_Mode_Value=====$checker_Connection_Mode");
                            print("Value Of Result = $result");
                            print("========DeforeDone-====");

                            try {
                              final response = await Api.salesInsert(
                                  GlobalVariables.hdr, GlobalVariables.dtl);
                              if (response[0]["Result"] == "O.K") {
                                await SQLiteDbProvider.db
                                    .updateListProducts(
                                    GlobalVariables.dtl);

                                List<PosTblDealersModel> dealerNum;
                                if (GlobalVariables.hdr[0].dealerId == 0) {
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
                                setState(() async {
                                  Navigator.pop(context);
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) =>
                                        saveInvoiceDialog(
                                            Type: 1,
                                            context: context,
                                            printEvent: () async {
                                              Navigator.push(context, MaterialPageRoute(builder: (context) {
                                                return BluetoothScreen3();
                                              }));
                                              //       AppNavigator.navigateTo(context, BluetoothScreen3());
                                              //   await generatePdfAndprint(
                                              //   DataOfDtl:
                                              //       GlobalVariables.dtl,
                                              //   DataOfHdr:
                                              //       GlobalVariables.hdr,
                                              // );

                                              // var userID = GlobalVariables
                                              //     .hdr[0].userCreate;
                                              // var agent = GlobalVariables
                                              //     .hdr[0].agentId;
                                              // var x = await SQLiteDbProvider
                                              //     .db
                                              //     .getMaxCode(2);
                                              // GlobalVariables.hdr.clear();
                                              // GlobalVariables.dtl.clear();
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
                                              // GlobalVariables.hdr.add(hdr1);
                                              // Navigator.pop(context);
                                            },
                                            whatsEvent: () async {
                                              File file =
                                              await generatePdfAndsendtowhatsapp(
                                                DataOfDtl:
                                                GlobalVariables.dtl,
                                                DataOfHdr:
                                                GlobalVariables.hdr,
                                              );
                                              await WhatsappShare
                                                  .isInstalled(
                                                  package: Package
                                                      .whatsapp)
                                                  .then((val) async {
                                                await WhatsappShare
                                                    .shareFile(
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
                                                  .getMaxCode(2);
                                              GlobalVariables.hdr.clear();
                                              GlobalVariables.dtl.clear();
                                              PosTblSalesModel hdr1 =
                                              PosTblSalesModel(
                                                  serialIdSqlite: x,
                                                  agentId: agent,
                                                  payKind: 1,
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
                                              GlobalVariables.hdr.add(hdr1);
                                              Navigator.pop(context);
                                            },
                                            finishEvent: () async {
                                              var userID = GlobalVariables
                                                  .hdr[0].userCreate;
                                              var agent = GlobalVariables
                                                  .hdr[0].agentId;
                                              var x = await SQLiteDbProvider
                                                  .db
                                                  .getMaxCode(2);
                                              GlobalVariables.hdr.clear();
                                              GlobalVariables.dtl.clear();
                                              PosTblSalesModel hdr1 =
                                              PosTblSalesModel(
                                                  serialIdSqlite: x,
                                                  agentId: agent,
                                                  payKind: 1,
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
                                              GlobalVariables.hdr.add(hdr1);
                                              Navigator.pop(context);
                                            },
                                            invoiceNum: GlobalVariables
                                                .hdr[0].serialIdSqlite
                                                .toString()),
                                  );
                                  if (_payKind == PayKind.cash) {
                                    await SQLiteDbProvider.db
                                        .addCashInvoice(GlobalVariables
                                        .hdr[0].docNetPrice);
                                  } else if (_payKind == PayKind.agel) {
                                    //     await SQLiteDbProvider.db.addCashInvoice(
                                    //      GlobalVariables.hdr[0].monyCash);
                                    GlobalVariables.hdr[0].monyCash = 0;

                                    await SQLiteDbProvider.db
                                        .addBalanceToDealerBalanceById(
                                        GlobalVariables
                                            .hdr[0].dealerId!,
                                        (GlobalVariables
                                            .hdr[0].docNetPrice));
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
                            //  GlobalVariables.hdr[0].serialIdSqlite
                            //   GlobalVariables.hdr[0].dealerId
                            //  'CREATE TABLE Pos_TblDealers (DealerID INTEGER,StoreId INTEGER,DealerCode TEXT,DealerName TEXT,GlRefID INTEGER,GlRefCode TEXT,DealerCat TEXT,SalPriceID INTEGER,PriceListID INTEGER,AllowCredit INTEGER,CreditLimit NUMERIC,AgentID INTEGER,RegionID INTEGER,Mobile Text,Address Text,Segel Text,TaxCard Text,DealerIDSqlite INTEGER)',

                            //   GlobalVariables.hdr[0].docTotal =
                            //       double.parse(controlerTotal.text);
                            //   GlobalVariables.hdr[0].discP =
                            //       double.parse(controlerDisc.text);
                            //   GlobalVariables.hdr[0].monyCash =
                            //       double.parse(controlerPaid.text);
                            //   GlobalVariables.hdr[0].note = controlerHdrNote.text;
                            //   calc();

                            // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            //  }
                          } else {
                            int? result = await SQLiteDbProvider.db
                                .saveSalesInv(
                                hdr: GlobalVariables.hdr[0],
                                dtl: GlobalVariables.dtl);
                            await SQLiteDbProvider.db
                                .updateListProducts(GlobalVariables.dtl);

                            List<PosTblDealersModel> dealerNum;
                            if (GlobalVariables.hdr[0].dealerId == 0) {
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
                            //   dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdr[0].dealerId.toString());
                            //   if(dealerNum[0] !=0){

                            // dealerNum= await SQLiteDbProvider.db.getDealerById(GlobalVariables.hdr[0].dealerId.toString());
                            //  print(dealerNum[0].mobile);

                            // } else if (dealerNum == 0){

                            // dealerNum= await SQLiteDbProvider.db.getDealerSqliteDealerid (GlobalVariables.hdr[0].dealerIDSqlite.toString());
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
                                        //    DataOfDtl: GlobalVariables.dtl,
                                        //       DataOfHdr: GlobalVariables.hdr,
                                        //       );
                                        Navigator.push(context, MaterialPageRoute(builder: (context) {
                                          return BluetoothScreen3();
                                        }));

                                        //  AppNavigator.navigateTo(context, PrintPage());
                                        //  AppNavigator.navigateTo(context, BluetoothScreen3());

                                        // var userID = GlobalVariables
                                        //     .hdr[0].userCreate;
                                        // var agent =
                                        //     GlobalVariables.hdr[0].agentId;
                                        // var x = await SQLiteDbProvider.db
                                        //     .getMaxCode(2);
                                        // GlobalVariables.hdr.clear();
                                        // GlobalVariables.dtl.clear();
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
                                        // GlobalVariables.hdr.add(hdr1);
                                        // Navigator.pop(context);
                                      },
                                      whatsEvent: () async {
                                        File file =
                                        await generatePdfAndsendtowhatsapp(
                                          DataOfDtl: GlobalVariables.dtl,
                                          DataOfHdr: GlobalVariables.hdr,
                                        );
                                        print(" File Name : ${file.path}");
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
                                            .hdr[0].userCreate;
                                        var agent =
                                            GlobalVariables.hdr[0].agentId;
                                        var x = await SQLiteDbProvider.db
                                            .getMaxCode(2);
                                        GlobalVariables.hdr.clear();
                                        GlobalVariables.dtl.clear();
                                        PosTblSalesModel hdr1 =
                                        PosTblSalesModel(
                                            serialIdSqlite: x,
                                            agentId: agent,
                                            payKind: 1,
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
                                        GlobalVariables.hdr.add(hdr1);
                                        Navigator.pop(context);
                                      },
                                      finishEvent: () async {
                                        var userID = GlobalVariables
                                            .hdr[0].userCreate;
                                        var agent =
                                            GlobalVariables.hdr[0].agentId;
                                        var x = await SQLiteDbProvider.db
                                            .getMaxCode(2);
                                        GlobalVariables.hdr.clear();
                                        GlobalVariables.dtl.clear();
                                        PosTblSalesModel hdr1 =
                                        PosTblSalesModel(
                                            serialIdSqlite: x,
                                            agentId: agent,
                                            payKind: 1,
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
                                        GlobalVariables.hdr.add(hdr1);
                                        Navigator.pop(context);
                                      },
                                      invoiceNum: GlobalVariables
                                          .hdr[0].serialIdSqlite
                                          .toString()),
                            );
                            if (_payKind == PayKind.cash) {
                              await SQLiteDbProvider.db.addCashInvoice(
                                  GlobalVariables.hdr[0].docNetPrice);
                            } else if (_payKind == PayKind.agel) {
                              // await SQLiteDbProvider.db.addCashInvoice(
                              //   GlobalVariables.hdr[0].monyCash);
                              GlobalVariables.hdr[0].monyCash = 0;

                              await SQLiteDbProvider.db
                                  .addBalanceToDealerBalanceById(
                                  GlobalVariables.hdr[0].dealerId!,
                                  (GlobalVariables.hdr[0].docNetPrice));
                            } else if (_payKind == PayKind.visa) {}

                            calc();
                            //   }
                            // }else {
                            //   print("Wrong happen");

                            // }
                          }
                          //  } else  if (GlobalVariables.dtl.isEmpty && GlobalVariables.hdr.isEmpty){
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

                          //  } else if (GlobalVariables.dtl.isEmpty ) {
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

                          //  } else if (GlobalVariables.hdr[0].dealerId == null ){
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
                      child: const Text('حفظ',style: TextStyle(color: Colors.white,fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w400),),
                    ),
                  ],
                )));
      },
      child: x,
    );
  }

}