import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../../../core/utils/network/cache_helper.dart';

// نموذج SalesModel

class InvoiceDetails extends StatefulWidget {
  var serialId;
  var dealerName;
  var disc;
  var docNetPrice;
  var date;
  var agent;

  InvoiceDetails(
      {super.key,
      this.serialId,
      this.dealerName,
      this.disc,
      this.docNetPrice,
      this.date,
      this.agent});
  @override
  InvoiceDetailsState createState() => InvoiceDetailsState();
}

class InvoiceDetailsState extends State<InvoiceDetails> {
  List<dynamic> salesList = []; // قائمة الفواتير الكاملة
  List<dynamic> filteredSalesList = []; // قائمة الفواتير المفلترة
  bool isLoading = true;
  var salee;

  double totalNetPrice = 0.0; // إجمالي المبيعات
  double totalDiscount = 0.0; // إجمالي الخصومات;
  var serialId;

  @override
  void initState() {
    super.initState();
    // تحميل جميع الفواتير عند بدء التطبيق بدون أي تاريخ
    serialId = widget.serialId;
    print(serialId);
    print(filteredSalesList);
    getSalesBillDtl();
  }

  // جلب جميع الفواتير
  Future<void> getSalesBillDtl() async {
    String? conn = CacheHelper.getData(key: "Conn_str");
    if (conn == null) {
      setState(() {
        isLoading = false;
      });
      throw Exception("Connection string not found!");
    }

    String url =
        "http://207.180.213.98:80/api/Select?proName=Api_SalesBillDtl&Params=[{    \"NserialID\" : \"${widget.serialId}\" }]&Constr=$conn";

    try {
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          salesList = jsonDecode(response.body); // حفظ جميع الفواتير
          filteredSalesList =
              List.from(salesList); // الإعداد لعرض جميع الفواتير في البداية
          print(filteredSalesList);
          print(salesList.length);
        });
      } else {
        print("Failed to fetch data: ${response.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  // تصفية الفواتير بناءً على الحقل المُحدد

  // حساب الإجماليات

  // تحديد التاريخ
  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        controller.text = DateFormat('MM-dd-yyyy').format(pickedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        title: Text("تفاصيل فاتورة المبيعات",
            style: TextStyle(
                fontSize: 14.5,
                color: Colors.white,
                fontWeight: FontWeight.w500)),
        centerTitle: true,
        actions: [
          IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.print,
                color: Colors.white,
                size: 23,
              ))
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            SizedBox(
              height: 15,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.attach_money,
                      size: 30,
                      color: Color.fromARGB(255, 83, 82, 82),
                    )),
                Text(" اسم العميل : ${widget.dealerName}",
                    style: TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(255, 83, 82, 82),
                        fontFamily: "alex",
                        fontWeight: FontWeight.w700)),
              ],
            ),
            SizedBox(
              height: 25,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(' اسم المندوب : ${widget.agent}',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(255, 83, 82, 82),
                        fontFamily: "alex",
                        fontWeight: FontWeight.w500)),
                Text(
                    ' التاريخ :  ${DateFormat('dd-MM-yyyy').format(DateTime.parse(widget.date))}',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color.fromARGB(255, 83, 82, 82),
                        fontFamily: "alex",
                        fontWeight: FontWeight.w500)),
              ],
            ),
            SizedBox(
              height: 12,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(' الخصم : ${widget.disc}',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(255, 83, 82, 82),
                        fontFamily: "alex",
                        fontWeight: FontWeight.w500)),
                Text(' الاجمالي : ${widget.docNetPrice}',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(255, 83, 82, 82),
                        fontFamily: "alex",
                        fontWeight: FontWeight.w500)),
              ],
            ),

            SizedBox(height: 20),
            Table(
              children: [
                // TableRow الأول
                TableRow(
                  decoration: const BoxDecoration(
                    color: Color(0xff5D8AA8),
                    border: Border.symmetric(
                        horizontal:
                            BorderSide(color: Color(0xff5D8AA8), width: 0.5)),
                  ),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.25,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 8.0),
                            child: const Text(
                              'الاجمالي',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontFamily: "alex",
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.25,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 8.0),
                            child: const Text(
                              'الكمية',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontFamily: "alex",
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.25,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 8.0),
                            child: const Text(
                              'السعر',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontFamily: "alex",
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.25,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 8.0),
                            child: const Text(
                              'المنتج',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontFamily: "alex",
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // TableRow الثاني
                TableRow(
                  decoration: const BoxDecoration(
                    border: Border.symmetric(
                        horizontal:
                            BorderSide(color: Color(0xff5D8AA8), width: 0.5)),
                  ),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Column(
                        children: filteredSalesList.isNotEmpty
                            ? filteredSalesList.map((sale) {
                                return InkWell(
                                  onTap: () {
                                    showDialog(
                                        context: context,
                                        builder: (context) {
                                          return StatefulBuilder(
                                            builder: (context,
                                                    StateSetter setState) =>
                                                AlertDialog(
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(0)),
                                              title: Text(
                                                'كشري',
                                                style: TextStyle(
                                                    fontSize: 15,
                                                    fontFamily: "alex"),
                                                textAlign: TextAlign.center,
                                              ),
                                              content: SingleChildScrollView(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    SizedBox(
                                                      height: 20,
                                                    ),
                                                    const Text(
                                                      "خطة التسعير",
                                                      style: TextStyle(
                                                          fontSize: 13.5,
                                                          fontFamily: "alex"),
                                                    ),
                                                    SizedBox(
                                                      height: 5,
                                                    ),
                                                    const SizedBox(
                                                      height: 10,
                                                    ),
                                                    Container(
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            const Text(
                                                              "الوحدة",
                                                              style: TextStyle(
                                                                  fontSize: 13,
                                                                  fontFamily:
                                                                      "alex"),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            Container(
                                                                height: 42,
                                                                width: double
                                                                    .infinity,
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        10,
                                                                    horizontal:
                                                                        5),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  border: Border.all(
                                                                      color: Colors
                                                                          .black54,
                                                                      width:
                                                                          0.5),
                                                                  borderRadius:
                                                                      const BorderRadius
                                                                          .all(
                                                                          Radius.circular(
                                                                              5.0) //                 <--- border radius here
                                                                          ),
                                                                ),
                                                                child: Text(
                                                                  'قطعة',
                                                                  style: TextStyle(
                                                                      fontFamily:
                                                                          "alex",
                                                                      fontSize:
                                                                          13),
                                                                )),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 20.0,
                                                    ),
                                                    Container(
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const Text(
                                                              "سعر البيع",
                                                              style: TextStyle(
                                                                  fontSize: 13,
                                                                  fontFamily:
                                                                      "alex"),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            TextField(
                                                                showCursor:
                                                                    false,
                                                                keyboardType:
                                                                    TextInputType
                                                                        .number,
                                                                style: TextStyle(
                                                                    fontFamily:
                                                                        "alex",
                                                                    fontSize:
                                                                        14),
                                                                decoration: InputDecoration(
                                                                    isCollapsed:
                                                                        true,
                                                                    contentPadding: EdgeInsets.symmetric(
                                                                        vertical:
                                                                            10,
                                                                        horizontal:
                                                                            5),
                                                                    enabledBorder: OutlineInputBorder(
                                                                        borderSide: BorderSide(
                                                                            color: Colors
                                                                                .black54,
                                                                            width:
                                                                                0.5)),
                                                                    focusedBorder: OutlineInputBorder(
                                                                        borderSide: BorderSide(
                                                                            color:
                                                                                Colors.black54,
                                                                            width: 0.5)))),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 20.0,
                                                    ),
                                                    Container(
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const Text(
                                                              "الكمية",
                                                              style: TextStyle(
                                                                  fontSize: 13,
                                                                  fontFamily:
                                                                      "alex"),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            Container(
                                                              child: Focus(
                                                                child: TextField(
                                                                    showCursor:
                                                                        false,
                                                                    keyboardType:
                                                                        TextInputType
                                                                            .number,
                                                                    style: const TextStyle(
                                                                        fontSize:
                                                                            13,
                                                                        fontFamily:
                                                                            "alex"),
                                                                    decoration: const InputDecoration(
                                                                        isCollapsed:
                                                                            true,
                                                                        contentPadding: EdgeInsets.symmetric(
                                                                            vertical:
                                                                                10,
                                                                            horizontal:
                                                                                5),
                                                                        enabledBorder:
                                                                            OutlineInputBorder(borderSide: BorderSide(color: Colors.black54, width: 0.5)),
                                                                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black54, width: 0.5)))),
                                                                onFocusChange:
                                                                    (hasFocus) {
                                                                  if (hasFocus ==
                                                                      false) {
                                                                    FocusScope.of(
                                                                            context)
                                                                        .unfocus();
                                                                  }
                                                                  ;
                                                                },
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              height: 20.0,
                                                            ),
                                                            const Text(
                                                              "اجمالي السعر",
                                                              style: TextStyle(
                                                                  fontFamily:
                                                                      'alex',
                                                                  fontSize: 13),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            Container(
                                                              height: 41,
                                                              width: double
                                                                  .infinity,
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          10,
                                                                      horizontal:
                                                                          5),
                                                              decoration:
                                                                  BoxDecoration(
                                                                border: Border.all(
                                                                    color: Colors
                                                                        .black54,
                                                                    width: 0.5),
                                                                borderRadius:
                                                                    const BorderRadius
                                                                        .all(
                                                                        Radius.circular(
                                                                            5.0) //                 <--- border radius here
                                                                        ),
                                                              ),
                                                              child: Text(
                                                                '500',
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        14,
                                                                    fontFamily:
                                                                        "alex"),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 20.0,
                                                    ),
                                                    Container(
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const Text(
                                                              "خصم قيمة",
                                                              style: TextStyle(
                                                                  fontFamily:
                                                                      "alex",
                                                                  fontSize: 13),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            Focus(
                                                              child: TextField(
                                                                  style: const TextStyle(
                                                                      fontSize:
                                                                          14.0,
                                                                      fontFamily:
                                                                          "alex"),
                                                                  showCursor:
                                                                      false,
                                                                  keyboardType:
                                                                      TextInputType
                                                                          .number,
                                                                  decoration: const InputDecoration(
                                                                      isCollapsed:
                                                                          true,
                                                                      contentPadding: EdgeInsets.symmetric(
                                                                          vertical:
                                                                              10,
                                                                          horizontal:
                                                                              5),
                                                                      enabledBorder: OutlineInputBorder(
                                                                          borderSide: BorderSide(
                                                                              color: Colors
                                                                                  .black54,
                                                                              width:
                                                                                  0.5)),
                                                                      focusedBorder: OutlineInputBorder(
                                                                          borderSide: BorderSide(
                                                                              color: Colors.black54,
                                                                              width: 0.5)))),
                                                              onFocusChange:
                                                                  (hasFocus) {
                                                                if (hasFocus ==
                                                                    false) {
                                                                  FocusScope.of(
                                                                          context)
                                                                      .unfocus();
                                                                }
                                                                ;
                                                              },
                                                            ),
                                                            const SizedBox(
                                                              height: 20.0,
                                                            ),
                                                            const Text(
                                                              "خصم نسبة",
                                                              style: TextStyle(
                                                                  fontFamily:
                                                                      "alex",
                                                                  fontSize: 13),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            TextField(
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        14.0,
                                                                    fontFamily:
                                                                        "alex"),
                                                                showCursor:
                                                                    false,
                                                                keyboardType:
                                                                    TextInputType
                                                                        .number,
                                                                decoration: const InputDecoration(
                                                                    isCollapsed:
                                                                        true,
                                                                    contentPadding: EdgeInsets.symmetric(
                                                                        vertical:
                                                                            10,
                                                                        horizontal:
                                                                            5),
                                                                    enabledBorder: OutlineInputBorder(
                                                                        borderSide: BorderSide(
                                                                            color: Colors
                                                                                .black54,
                                                                            width:
                                                                                0.5)),
                                                                    focusedBorder: OutlineInputBorder(
                                                                        borderSide: BorderSide(
                                                                            color:
                                                                                Colors.black54,
                                                                            width: 0.5)))),
                                                            const SizedBox(
                                                              height: 20.0,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Container(
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const Text(
                                                              "ملاحظات",
                                                              style: TextStyle(
                                                                  fontSize: 13,
                                                                  fontFamily:
                                                                      "alex"),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            TextField(
                                                              style: TextStyle(
                                                                  fontSize: 13,
                                                                  fontFamily:
                                                                      "alex"),
                                                              decoration: const InputDecoration(
                                                                  isCollapsed:
                                                                      true,
                                                                  contentPadding:
                                                                      EdgeInsets.symmetric(
                                                                          vertical:
                                                                              10,
                                                                          horizontal:
                                                                              5),
                                                                  enabledBorder: OutlineInputBorder(
                                                                      borderSide: BorderSide(
                                                                          color: Colors
                                                                              .black54,
                                                                          width:
                                                                              0.5)),
                                                                  focusedBorder: OutlineInputBorder(
                                                                      borderSide: BorderSide(
                                                                          color: Colors
                                                                              .black54,
                                                                          width:
                                                                              0.5))),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 20.0,
                                                    ),
                                                    SizedBox(
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const Text(
                                                              "رصيد الصنف",
                                                              style: TextStyle(
                                                                  fontFamily:
                                                                      "alex",
                                                                  fontSize: 13),
                                                            ),
                                                            const SizedBox(
                                                              height: 12.0,
                                                            ),
                                                            Container(
                                                              height: 41,
                                                              width: double
                                                                  .infinity,
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          10,
                                                                      horizontal:
                                                                          5),
                                                              decoration:
                                                                  BoxDecoration(
                                                                border: Border.all(
                                                                    color: Colors
                                                                        .black54,
                                                                    width: 0.5),
                                                                borderRadius:
                                                                    const BorderRadius
                                                                        .all(
                                                                        Radius.circular(
                                                                            5.0) //                 <--- border radius here
                                                                        ),
                                                              ),
                                                              child: Text(
                                                                '200',
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        14,
                                                                    fontFamily:
                                                                        "alex"),
                                                                //  CacheHelper.getData(key: "ConnectionMode") ? stockChange.toString() :
                                                              ),
                                                            )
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
                                                      backgroundColor:
                                                          Color(0xffBF4F51),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          5))),
                                                  onPressed: () async {},
                                                  child: const Text(
                                                    'حذف من الفاتورة',
                                                    style: TextStyle(
                                                        fontFamily: "alex",
                                                        fontSize: 13.5,
                                                        color: Colors.white),
                                                  ),
                                                ),
                                                ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          Color(0xff5D8AA8),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          5))),
                                                  onPressed: () async {},
                                                  child: const Text(
                                                    'متابعة',
                                                    style: TextStyle(
                                                        fontSize: 13.5,
                                                        fontFamily: "alex",
                                                        color: Colors.white),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        });
                                  },
                                  child: Row(
                                    children: [
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.25,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12.0, horizontal: 8.0),
                                        child: Text(
                                          "${sale['NetPrice']}",
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color:
                                                Color.fromARGB(255, 83, 82, 82),
                                            fontFamily: "alex",
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.25,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12.0, horizontal: 8.0),
                                        child: Text(
                                          "${sale['Quantity']}",
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color:
                                                Color.fromARGB(255, 83, 82, 82),
                                            fontFamily: "alex",
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.25,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12.0, horizontal: 8.0),
                                        child: Text(
                                          "${sale['totalPrice']}",
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color:
                                                Color.fromARGB(255, 83, 82, 82),
                                            fontFamily: "alex",
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.25,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12.0, horizontal: 8.0),
                                        child: Text(
                                          "${sale['ItemNameArabic']}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color:
                                                Color.fromARGB(255, 83, 82, 82),
                                            fontFamily: "alex",
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList()
                            : [
                                Center(
                                  child: Text("No sales found."),
                                ),
                              ],
                      ),
                    ),
                  ],
                ),
              ],
            )

            // Container(
            //   child: filteredSalesList.isNotEmpty
            //       ? ListView.builder(
            //     itemCount: filteredSalesList.length,
            //     itemBuilder: (context, index) {
            //       var sale = filteredSalesList[index];
            //       return Container(
            //         margin: EdgeInsets.only(bottom: 10),
            //         child: ListTile(
            //           isThreeLine: true,
            //           shape: RoundedRectangleBorder(
            //               side: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
            //           ),
            //           contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 10),
            //           title: Text("اسم الصنف: ${sale['ItemNameArabic']}", style: TextStyle(fontSize: 14,color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
            //           subtitle: Container(padding: EdgeInsets.only(top: 12),child: Text("السعر: ${sale['NetPrice']}", style: TextStyle(fontSize: 14,color:  Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500))),
            //           trailing: Column(
            //             mainAxisSize: MainAxisSize.min,
            //             children: [
            //               Text("الكمية: ${sale['Quantity']}", style: TextStyle(fontSize: 14,color:  Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
            //               SizedBox(height: 12,),
            //               Text("الخصم: ${sale['TotDiscDtl']}", style: TextStyle(fontSize: 14,color:  Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
            //
            //
            //             ],
            //           ),
            //           onTap: (){
            //             print(sale['SerialID']);
            //             // Navigator.of(context).push(MaterialPageRoute(builder: (context){
            //             //   return InvoiceDetails(salee: sale['SerialID'],);
            //             //
            //             // }));
            //           },
            //         ),
            //       );
            //     },
            //   )
            //       : Center(
            //     child: Text("No sales found."),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
