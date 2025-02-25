import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/UI/S/read_invoice_offline.dart';
import 'package:pediaPOS/UI/S/sqf.dart';
import 'package:pediaPOS/UI/S/sqf_det.dart';
import 'package:pediaPOS/UI/S/sqf_pdf.dart';
import 'package:pediaPOS/UI/S/update_sqflite_details.dart';
import 'package:pediaPOS/UI/S/sql.dart';
import 'package:pediaPOS/bluetooth_module/blue_tooth_scanner.dart';
import 'package:sqflite/sqflite.dart';
import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../core/utils/functions/backPage.dart';
import '../../core/utils/network/cache_helper.dart';
// نموذج SalesModel

class InvoiceDetails1 extends StatefulWidget {
  var serialId;
  var dealerName;
  var disc;
  var docNetPrice;
  var date;
  var agent;

  InvoiceDetails1({this.serialId, this.dealerName, this.disc, this.docNetPrice, this.date, this.agent});
  @override
  InvoiceDetailsState createState() => InvoiceDetailsState();
}

class InvoiceDetailsState extends State<InvoiceDetails1> {
  SQLiteDbProvi sql = SQLiteDbProvi();
  late final Database db; // قاعدة البيانات (يتم تمريرها من الشاشة الرئيسية)
  Future<void> deleteSalesDetailsBySerialId(int itemId, int serialIdSqlite) async {
    final db = await SQLiteDbProvi.db.database;

    // حذف البيانات بناءً على serialIdSqlite
    await db!.delete(
      'Pos_TblSalesDtl',
      where: 'itemId = ? AND serialIdSqlite = ?',
      whereArgs: [itemId, serialIdSqlite],
    );

    print('تم حذف البيانات المرتبطة بـ serialIdSqlite = $serialId.');
  }

  List<dynamic> salesList = []; // قائمة الفواتير الكاملة
  bool isLoading = true;
  var salee;
  late Future<List<PosTblSalesDtlModel>> salesData;

  double totalNetPrice = 0.0; // إجمالي المبيعات
  double totalDiscount = 0.0; // إجمالي الخصومات
  var serialId;

  Future<void> loadInvoiceData() async {
    final db = await SQLiteDbProvi.db.database;

    final result = await db!.query(
      'Pos_TblSales',
      where: 'SerialIdSqlite = ?',
      whereArgs: [widget.serialId],
    );

    if (result.isNotEmpty) {
      setState(() {
        final invoice = PosTblSalesModel.fromJson(result.first);
        widget.docNetPrice = invoice.docNetPrice;  // تحديث الإجمالي
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // تحميل جميع الفواتير عند بدء التطبيق
    serialId = widget.serialId;
    salesData = SQLiteDbProvi.db.getDtlData(serialId);
    print(salesData);
    loadInvoiceData();
  }

  // حساب الإجماليات بعد حذف المنتج
  void updateTotals(List<PosTblSalesDtlModel> updatedSalesList) {
    double newTotal = 0.0;
    updatedSalesList.forEach((sale) {
      newTotal += sale.netPrice; // نستخدم netPrice لحساب الإجمالي
    });
    setState(() {
      totalNetPrice = newTotal; // تحديث الإجمالي
      widget.docNetPrice = totalNetPrice; // تحديث الإجمالي في واجهة المستخدم
    });
  }

  Future<void> updateInvoiceNetPrice(int serialId, double newNetPrice) async {
    final db = await SQLiteDbProvi.db.database;

    await db!.update(
      'Pos_TblSales',
      {'DocNetPrice': newNetPrice},  // تحديث docNetPrice
      where: 'SerialIdSqlite = ?',
      whereArgs: [serialId],
    );
  }

  // تصفية المنتجات المكررة عند تحميل البيانات
  Future<List<PosTblSalesDtlModel>> loadSalesDetails() async {
    final db = await SQLiteDbProvi.db.database;

    // استرجاع بيانات الفاتورة
    final result = await db!.query('Pos_TblSalesDtl', where: 'SerialIdSqlite = ?', whereArgs: [widget.serialId]);

    // تصفية المنتجات المكررة بناءً على itemId
    List<PosTblSalesDtlModel> salesList = result.map((e) => PosTblSalesDtlModel.fromJson(e)).toList();
    var uniqueSalesList = <PosTblSalesDtlModel>[];

    for (var sale in salesList) {
      if (!uniqueSalesList.any((item) => item.itemId == sale.itemId)) {
        uniqueSalesList.add(sale);
      }
    }

    return uniqueSalesList;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        title: Text("تفاصيل فاتورة المبيعات",style: TextStyle(fontWeight: FontWeight.w500,fontFamily: "alex",fontSize: 14.5,color: Colors.white),),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(onPressed: (){


          }, icon: Icon(Icons.print,size: 23,color: Colors.white,))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            SizedBox(height: 15,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(onPressed: (){}, icon: Icon(Icons.edit_note,size: 29,color: Color.fromARGB(255, 83, 82, 82),)),
                Text(" اسم العميل : ${widget.dealerName}", style: TextStyle(fontSize: 14,color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w700)),
            ],),
            SizedBox(height: 20,),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(' اسم المندوب : ${widget.agent}', style: TextStyle(fontSize: 14,color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
                Text(' التاريخ :  ${DateFormat('dd-MM-yyyy').format(DateTime.parse(widget.date))}', style: TextStyle(fontSize: 15,color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
              ],
            ),
            SizedBox(height: 15,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(' الخصم : ${widget.disc}', style: TextStyle(fontSize: 14,color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
                Text(' الاجمالي : ${widget.docNetPrice}', style: TextStyle(fontSize: 14,color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500)),
              ],
            ),
            SizedBox(height: 20),
        Table(
          children: [
            TableRow(
              decoration: const BoxDecoration(
                color: Color(0xff5D8AA8),
                border: Border.symmetric(horizontal: BorderSide(color: Color(0xff5D8AA8), width: 0.5)),
              ),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [



                      Container(
                        width: MediaQuery.of(context).size.width * 0.25,
                        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                        child: const Text('الاجمالي', style: TextStyle(fontSize: 14, color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.25,
                        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                        child: const Text('الكمية', style: TextStyle(fontSize: 14, color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.25,
                        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                        child: const Text('السعر', style: TextStyle(fontSize: 14, color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.25,
                        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                        child: const Text('المنتج', style: TextStyle(fontSize: 14, color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            TableRow(
              decoration: const BoxDecoration(
                border: Border.symmetric(horizontal: BorderSide(color: Color(0xff5D8AA8), width: 0.5)),
              ),
              children: [
                FutureBuilder<List<PosTblSalesDtlModel>>(
                  future: loadSalesDetails(), // استخدام الدالة المعدلة
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(child: Text("No Data Available"));
                    } else {
                      final salesList = snapshot.data!;
                      return Stack(
                        children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                      ...salesList.map((sale) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [



                              Container(
                                width: MediaQuery.of(context).size.width * 0.25,
                                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                                child: Text(sale.netPrice.toString(), style: TextStyle(fontSize: 15, color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.25,
                                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                                child: Text(sale.quantity.toString(), style: TextStyle(fontSize: 15, color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.25,
                                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                                child: Text(sale.totalPrice.toString(), style: TextStyle(fontSize: 15, color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.25,
                                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                                child: Text(sale.itemName, style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82),fontFamily: "alex",fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                        SizedBox(height: 30,),

                            Align(
                              alignment: Alignment.bottomLeft,
                              child: FloatingActionButton(
                                onPressed: () {
                                  final List<Map<String, dynamic>> productList = salesList.map((sale) {
                                    return {
                                      'itemName': sale.itemName,
                                      'quantity': sale.quantity,
                                      'netPrice': sale.netPrice,
                                      'totalPrice': sale.totalPrice,
                                    };
                                  }).toList();
                                  Navigator.of(context).push(MaterialPageRoute(builder: (context){
                                    return Invoicee(
                                      len: productList,
                                      total: widget.docNetPrice,
                                    );
                                  }));
                                  print(productList);
                                },
                                child: Icon(
                                  Icons.print,
                                  size: 23,
                                  color: Colors.white,
                                ),
                                backgroundColor: Colors.blueGrey,

                              ),
                            ),
                    ]
                    ),

                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        )


        // Expanded(
            //   // child: FutureBuilder<List<PosTblSalesDtlModel>>(
            //   //   future: loadSalesDetails(),  // استخدام الدالة المعدلة
            //   //   builder: (context, snapshot) {
            //   //     if (snapshot.connectionState == ConnectionState.waiting) {
            //   //       return Center(child: CircularProgressIndicator());
            //   //     } else if (snapshot.hasError) {
            //   //       return Center(child: Text("Error: ${snapshot.error}"));
            //   //     } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            //   //       return Center(child: Text("No Data Available"));
            //   //     } else {
            //   //       final salesList = snapshot.data!;
            //   //       return ListView.builder(
            //   //         itemCount: salesList.length,
            //   //         itemBuilder: (context, index) {
            //   //           final sale = salesList[index];
            //   //           return Column(
            //   //             children: [
            //   //               Container(
            //   //                 margin: EdgeInsets.only(bottom: 10),
            //   //                 child: ListTile(
            //   //                     isThreeLine: true,
            //   //                     shape: RoundedRectangleBorder(
            //   //                         side: BorderSide(color: Color(0xff2BA4C8), width: 0.5)
            //   //                     ),
            //   //                     contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            //   //                     title: Text("اسم الصنف : ${sale.itemName}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                     subtitle: Column(
            //   //                       children: [
            //   //                         Text("السعر : ${sale.totalPrice}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                         Text("الكميه : ${sale.quantity}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                         Text("اجمالي السعر : ${sale.netPrice}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                         Text("خصم قيمة : ${sale.discvDtl}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                         Text("خصم نسبة : ${sale.discPDtl}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                         Text("ملاحظات : ${sale.salesDtlNote}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                         Text("s : ${sale.serialIdSqlite}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                         Text("serial : ${widget.serialId}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //
            //   //                         Text("رصيد الصنف : ${sale.priceID}", style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 83, 82, 82), fontFamily: "alex", fontWeight: FontWeight.w500, height: 2.5)),
            //   //                       ],
            //   //                     ),
            //   //                     trailing: IconButton(
            //   //                       icon: Icon(Icons.delete, color: Colors.red),
            //   //                       onPressed: () async {
            //   //                         // حفظ المبلغ الذي سيتم حذفه
            //   //                         num deletedPrice = sale.totalPrice;
            //   //
            //   //                         // حذف المنتج من قاعدة البيانات باستخدام itemId و serialId
            //   //                         await deleteSalesDetailsBySerialId(sale.itemId,sale.serialIdSqlite);
            //   //
            //   //                         setState(() {
            //   //                           // إزالة المنتج من القائمة المحلية
            //   //                           salesList.removeAt(index);
            //   //
            //   //                           // تحديث الإجمالي بعد الحذف
            //   //                           updateTotals(salesList);
            //   //                         });
            //   //
            //   //                         // تحديث إجمالي الفاتورة في قاعدة البيانات بعد الحذف
            //   //                         num updatedDocNetPrice = salesList.fold(0, (sum, item) => sum + item.netPrice);
            //   //
            //   //                         // تحديث إجمالي الفاتورة في قاعدة البيانات
            //   //                         await updateInvoiceNetPrice(widget.serialId, updatedDocNetPrice.toDouble());
            //   //
            //   //                         // إظهار رسالة نجاح أو إخطار بتحديث الفاتورة
            //   //                         ScaffoldMessenger.of(context).showSnackBar(
            //   //                           SnackBar(content: Text("تم حذف المنتج وتحديث الإجمالي")),
            //   //                         );
            //   //                       },
            //   //                     )
            //   //
            //   //                 ),
            //   //               ),
            //   //
            //   //               IconButton(
            //   //                 onPressed: () async {
            //   //                   // ننتظر عودة الصفحة مع القيمة
            //   //                   bool? result = await Navigator.of(context).push(
            //   //                     MaterialPageRoute(builder: (context) {
            //   //                       return EditSaleDetailScreen(
            //   //                         itemId: sale.itemId,
            //   //                         itemPriceController: sale.totalPrice.toDouble(),
            //   //                         quantityController: sale.quantity.toDouble(),
            //   //                         discvDtlController: sale.discvDtl.toDouble(),
            //   //                         discPDtlController: sale.discPDtl.toDouble(),
            //   //                         salesDtlNoteController: sale.salesDtlNote.toString(),
            //   //                       );
            //   //                     }),
            //   //                   );
            //   //
            //   //                   // إذا تم إرجاع true، يعني أنه تم التعديل، لذا نقوم بإعادة تحميل البيانات
            //   //                   if (result == true) {
            //   //                     setState(() {
            //   //                       // تحديث البيانات هنا بعد التعديل
            //   //                     });
            //   //                   }
            //   //                 },
            //   //                 icon: Icon(Icons.edit),
            //   //               ),
            //   //
            //   //
            //   //               IconButton(onPressed: () {
            //   //                 final List<Map<String, dynamic>> productList = salesList.map((sale) {
            //   //                   return {
            //   //                     'itemName': sale.itemName,
            //   //                     'quantity': sale.quantity,
            //   //                     'netPrice': sale.netPrice,
            //   //                     'totalPrice': sale.totalPrice,
            //   //                   };
            //   //                 }).toList();
            //   //                 Navigator.of(context).push(MaterialPageRoute(builder: (context){
            //   //                   return Invoicee(
            //   //                     len: productList,
            //   //                     itemname: sale.itemName,
            //   //                     qun: sale.itemId,
            //   //                     qunt: sale.quantity,
            //   //                     price: sale.netPrice,
            //   //                     total: widget.docNetPrice,
            //   //                   );
            //   //                 }));
            //   //                 print(productList);
            //   //               }, icon: Icon(Icons.print)),
            //   //             ],
            //   //           );
            //   //         },
            //   //       );
            //   //     }
            //   //   },
            //   // ),
            // ),
          ],
        ),
      ),
    );
  }
}
