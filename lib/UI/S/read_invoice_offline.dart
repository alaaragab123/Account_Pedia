import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pediaPOS/UI/S/dropdown_offline.dart';
import 'package:pediaPOS/UI/S/sqf.dart';
import 'package:pediaPOS/UI/S/invoice_details_offline.dart';
import 'package:pediaPOS/UI/S/update_sqflite_header.dart';
import 'package:pediaPOS/UI/homeNew.dart';

import '../../Data/Models/SQLiteModels/pos_tblsales_model.dart';

import 'package:intl/intl.dart';

class SalesDataScreen extends StatefulWidget {
  @override
  _SalesDataScreenState createState() => _SalesDataScreenState();
}

class _SalesDataScreenState extends State<SalesDataScreen> {
  late Future<List<PosTblSalesModel>> _salesData;
  List<PosTblSalesModel> _allSales = [];
  List<PosTblSalesModel> _filteredSales = [];
  TextEditingController _searchController = TextEditingController();

  // متغيرات لتاريخ الفاتورة
  DateTime? _startDate;
  DateTime? _endDate;

  // إجمالي الخصم والسعر
  double _totalDiscount = 0;
  double _totalPrice = 0;

  @override
  void initState() {
    super.initState();
    _loadSalesData();
    _searchController.addListener(_filterSalesByNameOrInvoice);

  }

  // تحميل البيانات
  void _loadSalesData() {
    _salesData = SQLiteDbProvid.db.getHdrData();
    _salesData.then((data) {
      setState(() {
        _allSales = data;
        _filteredSales = data;
        print(_filteredSales);
        _calculateTotals(); // حساب الإجماليات عند تحميل البيانات
      });
    });
  }

  // حساب الإجمالي (السعر والخصم)
  void _calculateTotals() {
    _totalDiscount = _filteredSales.fold(0, (sum, sale) => sum + (sale.totDisc ?? 0));
    _totalPrice = _filteredSales.fold(0, (sum, sale) => sum + (sale.docNetPrice ?? 0));
  }

  // فلترة البحث برقم الفاتورة أو اسم العميل
  void _filterSalesByNameOrInvoice() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSales = _allSales.where((sale) {
        return sale.dealerName.toLowerCase().contains(query) ||
            sale.serialIdSqlite.toString().contains(query);
      }).toList();
      _calculateTotals(); // إعادة حساب الإجماليات بعد الفلترة
    });
  }

  // فلترة البحث بالتاريخ
  void _filterSalesByDate() {
    if (_startDate != null && _endDate != null) {
      setState(() {
        _filteredSales = _allSales.where((sale) {
          DateTime saleDate = DateTime.parse(sale.createDate.toString());
          return saleDate.isAfter(_startDate!.subtract(Duration(days: 1))) &&
              saleDate.isBefore(_endDate!.add(Duration(days: 1)));
        }).toList();
        _calculateTotals(); // إعادة حساب الإجماليات بعد الفلترة
      });
    }
  }

  // اختيار التاريخ
  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        if (isStartDate) {
          _startDate = pickedDate;
        } else {
          _endDate = pickedDate;
        }
      });
      _filterSalesByDate();
    }
  }
  void _deleteSale(int serialId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('تأكيد الحذف',style: TextStyle(fontSize: 15,fontFamily: "alex",fontWeight: FontWeight.w700),textAlign: TextAlign.right,),
          content: Text('هل أنت متأكد من أنك تريد حذف هذه الفاتورة؟',style: TextStyle(fontSize: 14.5,fontFamily: "alex",fontWeight: FontWeight.w500),textAlign: TextAlign.right,),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();  // إغلاق مربع الحوار
              },
              child: Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                SQLiteDbProvid.db.deleteSale(serialId).then((_) {
                  setState(() {
                    _loadSalesData(); // إعادة تحميل البيانات بعد الحذف
                  });
                  Navigator.of(context).pop(); // إغلاق مربع الحوار بعد الحذف
                });
              },
              child: Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        title: Text(
          "فواتير المبيعات الاوفلاين",
          style: TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context){
              return  HomeNewScreen();
            }));          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            DropDownt1(),
            SizedBox(height: 10),
            // البحث برقم الفاتورة واسم العميل
            Container(
              child: TextField(
                controller: _searchController,
                textAlign: TextAlign.end,
                decoration: InputDecoration(
                  hintText: "بحث برقم الفاتورة او اسم العميل",
                  hintStyle: TextStyle(fontSize: 14,color: Colors.black54),
                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                  ),
                  focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                  ),
                  isCollapsed: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 15,horizontal: 10),

                ),
              ),
            ),
            SizedBox(height: 10),

            // البحث بالتاريخ
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, true),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        hintText: "التاريخ الي",
                        hintStyle: TextStyle(fontSize: 14,color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                        ),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                        ),
                        isCollapsed: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 15,horizontal: 10),

                      ),
                      child: Text(
                        _startDate != null
                            ? DateFormat('yyyy-MM-dd').format(_startDate!)
                            : "التاريخ من",
                            style: TextStyle(fontSize: 14,color: Colors.black54),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, false),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        hintText: "التاريخ الي",
                        hintStyle: TextStyle(fontSize: 14,color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                        ),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                        ),
                        isCollapsed: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 15,horizontal: 10),

                      ),
                      child: Text(
                        _endDate != null
                            ? DateFormat('yyyy-MM-dd').format(_endDate!)
                            : "التاريخ إلى",
                        style: TextStyle(fontSize: 14,color: Colors.black54),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            // قائمة الفواتير
            Expanded(
              child: _filteredSales.isEmpty
                  ? Center(child: Text("لا توجد فواتير"))
                  : ListView.builder(
                itemCount: _filteredSales.length,
                itemBuilder: (context, index) {
                  final sale = _filteredSales[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      isThreeLine: true,
                      shape: RoundedRectangleBorder(
                          side: BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
                      contentPadding:
                      EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("اسم العميل : ${sale.dealerName}",
                            style: TextStyle(
                                fontSize: 14,
                                color: Color.fromARGB(255, 83, 82, 82),
                                fontFamily: "alex",
                                fontWeight: FontWeight.w500,
                                height: 2.5),),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red,size: 22,),
                            onPressed: () {
                              _deleteSale(sale.serialIdSqlite);
                            },
                          ),
                        ],
                      ),

                      subtitle: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                          "الاجمالي : ${sale.docNetPrice}",
                          style: TextStyle(
                              fontSize: 14,
                              color: Color.fromARGB(255, 83, 82, 82),
                              fontFamily: "alex",
                              fontWeight: FontWeight.w500,
                              height: 2.5),
                        ),
                          Text(
                            "الخصم : ${sale.totDisc}",
                            style: TextStyle(
                                fontSize: 14,
                                color: Color.fromARGB(255, 83, 82, 82),
                                fontFamily: "alex",
                                fontWeight: FontWeight.w500,
                                height: 2.5),
                          ),
                      ]
                      ),
                      // trailing: IconButton(
                      //   icon: Icon(Icons.delete, color: Colors.red),
                      //   onPressed: () {
                      //     _deleteSale(sale.serialIdSqlite);
                      //   },
                      // ),
                      onTap: () {
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (context) {
                          return InvoiceDetails1(
                            serialId: sale.serialIdSqlite,
                            dealerName: sale.dealerName,
                            disc: sale.discV,
                            docNetPrice: sale.docNetPrice,
                            date: sale.docDate,
                            agent: sale.agentId,
                          );
                        }));
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        padding: const EdgeInsets.all(0),height: 60,
        color: Color(0xff009579),
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: Row(
            children: [
              Expanded(child: Container(color: Color(0xff415769),padding: EdgeInsets.only(right: 7,left: 7),alignment: Alignment.center,height: 60, child: Text("اجمالي السعر: ${_totalPrice.toStringAsFixed(2)}", style: TextStyle(fontSize: 14,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500)))),
              Expanded(child: Container(color: Color(0xff009579),padding: EdgeInsets.only(right: 7,left: 7),alignment: Alignment.center,height: 60,child: Text("اجمالي الخصم: ${_totalDiscount.toStringAsFixed(2)}", style: TextStyle(fontSize: 14,color: Colors.white,fontFamily: "alex",fontWeight: FontWeight.w500))),)
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
