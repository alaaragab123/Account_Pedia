import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Globals/GlobalVariables.dart';
import 'package:pediaPOS/UI/Sales/Edit_invoice.dart';
import 'package:pediaPOS/UI/Sales/Invoices_select.dart';
import 'package:pediaPOS/UI/Sales/invoice_select_offer.dart';
import 'package:pediaPOS/UI/Sales/stores_select.dart';
import 'package:pediaPOS/UI/homeNew.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';

class SalesDataOffline extends StatefulWidget {
  @override
  _SalesDataScreenState1 createState() => _SalesDataScreenState1();
}

class _SalesDataScreenState1 extends State<SalesDataOffline> {
  final TextEditingController _dateController = TextEditingController();
  late int PriceSaleIdOfDealerSelected = 0;
  bool showDealerSearch = true;
  var controlerDealerName = TextEditingController();

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _dateController.text =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        title: Text(
          "فواتير المبيعات الغير مرسله",
          style: TextStyle(
              fontSize: 15, color: Colors.white, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            Navigator.of(context)
                .pushReplacement(MaterialPageRoute(builder: (context) {
              return HomeNewScreen();
            }));
          },
        ),
        actions: [
          IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.search,
                color: Colors.white,
                size: 23,
              ))
        ],
      ),
      body: Column(
        children: [
          // Form section (fixed at the top)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12),
            child: Form(
              child: Column(
                children: [
                  InvoicesDownt11(),
                  SizedBox(
                    height: 10,
                  ),
                  StoresDropDown(),
                  SizedBox(
                    height: 10,
                  ),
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
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: TextFormField(
                                    controller: controller,
                                    focusNode: focusNode,
                                    autofocus: false,
                                    style: TextStyle(fontSize: 14),
                                    textAlign: TextAlign.right,
                                    decoration: const InputDecoration(
                                        enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Color(0xff415769),
                                                width: 0.5)),
                                        focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Color(0xff415769),
                                                width: 0.5)),
                                        isCollapsed: true,
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 12, horizontal: 10),
                                        hintText: 'اسم العميل',
                                        hintStyle: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54))),
                              );
                            },
                            //   **************
                            itemBuilder: (context, dealer) {
                              final x = dealer;
                              return ListTile(
                                title: Text(
                                  "${x.dealerName}",
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                      fontFamily: "alex"),
                                ),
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
                  SizedBox(height: 10),
                  TextFormField(
                    showCursor: false,
                    style: TextStyle(fontFamily: "alex", fontSize: 14),
                    textAlign: TextAlign.right,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "رقم الفاتورة",
                      hintStyle: TextStyle(fontSize: 13.5),
                      isCollapsed: true,
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 13, horizontal: 7),
                      enabledBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 13, horizontal: 7),
                      hintText: "تاريخ الفاتورة",
                      hintStyle: TextStyle(fontSize: 14),
                      enabledBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.black54, width: 0.5),
                      ),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    onTap: () => _selectDate(context),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a date';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          // List section (scrollable)
          Expanded(
            child: ListView.builder(
              itemCount: 10,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    Navigator.of(context)
                        .push(MaterialPageRoute(builder: (context) {
                      return EditInvoiceScreen();
                    }));
                  },
                  child: Card(
                    color: Color(0xFF627A9D),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.only(bottomLeft: Radius.circular(30)),
                    ),
                    margin: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 12.0),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // النصوص وأيقونة الطباعة على اليمين
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.delete_outline,
                                      size: 25, color: Colors.white),
                                  onPressed: () {
                                    AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.info,
                                      animType: AnimType.rightSlide,
                                      btnOkColor: Color(0xFFD32F2F),
                                      btnCancelColor: Color(0xFF4A648C),
                                      desc: ' ! هل تريد حذف الفاتورة ',
                                      descTextStyle: TextStyle(fontSize: 16),
                                      btnCancelOnPress: () {},
                                      btnOkText: "نعم",
                                      btnCancelText: "لا",
                                      btnOkOnPress: () {},
                                    )..show();
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.print,
                                      size: 26, color: Colors.white),
                                  onPressed: () {},
                                ),
                                SizedBox(
                                    width: 8), // مسافة بين الأيقونة والنصوص
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "اسم العميل: احمد حمدي",
                                      style: TextStyle(
                                          fontSize: 13.5, color: Colors.white),
                                    ),
                                    SizedBox(
                                        height:
                                            14), // مسافة بين الاسم والإجمالي
                                    Text(
                                      "اجمالي السعر: 4000",
                                      style: TextStyle(
                                          fontSize: 13.5, color: Colors.white),
                                    ),
                                    SizedBox(
                                        height:
                                            14), // مسافة بين الاسم والإجمالي
                                    Text(
                                      "اجمالي الخصم: 200",
                                      style: TextStyle(
                                          fontSize: 13.5, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // أيقونة الحذف على اليسار
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        padding: const EdgeInsets.all(0),
        height: 60,
        color: Color(0xff009579),
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: Row(
            children: [
              Expanded(
                  child: Container(
                      color: Color(0xff415769),
                      padding: EdgeInsets.only(right: 7, left: 7),
                      alignment: Alignment.center,
                      height: 60,
                      child: Text("اجمالي السعر: 100",
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontFamily: "alex",
                              fontWeight: FontWeight.w500)))),
              Expanded(
                child: Container(
                    color: Color(0xff009579),
                    padding: EdgeInsets.only(right: 7, left: 7),
                    alignment: Alignment.center,
                    height: 60,
                    child: Text("اجمالي الخصم: 200",
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontFamily: "alex",
                            fontWeight: FontWeight.w500))),
              )
            ],
          ),
        ),
      ),
    );
  }
}
