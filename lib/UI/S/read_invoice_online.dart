// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
// import 'package:pediaPOS/UI/S/dropdown_online.dart';
// import 'package:pediaPOS/UI/S/invoice_details_online.dart';
// import 'package:pediaPOS/UI/homeNew.dart';
//
// import '../../core/utils/network/cache_helper.dart';
//
// // نموذج SalesModel
// class SalesModel {
//   String serialUser;
//   String dealerName;
//   double disc;
//   double docNetPrice;
//   int serialID;
//   var agent;
//   var date;
//
//   SalesModel({
//     required this.serialUser,
//     required this.dealerName,
//     required this.disc,
//     required this.docNetPrice,
//     required this.serialID,
//     required this.agent,
//     required this.date,
//   });
//
//   factory SalesModel.fromJson(Map<String, dynamic> json) {
//     return SalesModel(
//         serialUser: json['SerialUser'],
//         dealerName: json['DealerName'],
//         disc: json['DiscV'] == null ? 0.0 : json["DiscV"],
//         docNetPrice: json['DocNetPrice'] == null ? 0.0 : json["DocNetPrice"],
//         serialID: json['SerialID'],
//         agent: json['AgentNameArabic'],
//         date: json['doc_Date']);
//   }
// }
//
// class SalesScreen extends StatefulWidget {
//   @override
//   SalesScreenState createState() => SalesScreenState();
// }
//
// class SalesScreenState extends State<SalesScreen> {
//   final TextEditingController _dateFromController = TextEditingController();
//   final TextEditingController _dateToController = TextEditingController();
//   final TextEditingController _invoiceNumberController =
//       TextEditingController();
//   final TextEditingController _customerNameController = TextEditingController();
//   List<dynamic> salesList = []; // قائمة الفواتير الكاملة
//   List<dynamic> filteredSalesList = []; // قائمة الفواتير المفلترة
//   bool isLoading = true;
//
//   double totalNetPrice = 0.0; // إجمالي المبيعات
//   double totalDiscount = 0.0; // إجمالي الخصومات
//
//   @override
//   void initState() {
//     super.initState();
//     // تحميل جميع الفواتير عند بدء التطبيق بدون أي تاريخ
//     getSalesBills();
//   }
//
//   // جلب جميع الفواتير
//   Future<void> getSalesBills() async {
//     String? conn = CacheHelper.getData(key: "Conn_str");
//     if (conn == null) {
//       setState(() {
//         isLoading = false;
//       });
//       throw Exception("Connection string not found!");
//     }
//
//     String url =
//         "http://207.180.213.98:80/api/Select?proName=Api_SalesTotals&Params=[{ \"NcompanyID\" : \"100\" }]&Constr=$conn";
//
//     try {
//       var response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         setState(() {
//           salesList = jsonDecode(response.body);
//
//           // ترتيب الفواتير حسب أحدث SerialUser
//           salesList.sort((a, b) {
//             int serialA = int.tryParse(a['SerialUser'].toString()) ?? 0;
//             int serialB = int.tryParse(b['SerialUser'].toString()) ?? 0;
//             return serialB.compareTo(serialA); // ترتيب تنازلي
//           });
//
//           filteredSalesList = List.from(salesList); // لعرضها في البداية
//           calculateTotals(); // تحديث الإجماليات
//         });
//       } else {
//         print("Failed to fetch data: ${response.statusCode}");
//       }
//     } catch (e) {
//       print("Error: $e");
//     }
//   }
//
//   // تصفية الفواتير بناءً على الحقل المُحدد
//   void filterSales(String filterType) {
//     String invoiceNumber = _invoiceNumberController.text.trim();
//     String customerName = _customerNameController.text.trim().toLowerCase();
//     String fromDate = _dateFromController.text.trim();
//     String toDate = _dateToController.text.trim();
//
//     setState(() {
//       // إفراغ الحقول الأخرى بناءً على نوع البحث
//       if (filterType == "invoice") {
//         _customerNameController.clear();
//         _dateFromController.clear();
//         _dateToController.clear();
//         filteredSalesList = salesList.where((sale) {
//           return invoiceNumber.isEmpty ||
//               sale['SerialID'].toString().contains(invoiceNumber);
//         }).toList();
//       } else if (filterType == "customer") {
//         _invoiceNumberController.clear();
//         _dateFromController.clear();
//         _dateToController.clear();
//         filteredSalesList = salesList.where((sale) {
//           return customerName.isEmpty ||
//               sale['DealerName'].toLowerCase().contains(customerName);
//         }).toList();
//       } else if (filterType == "date") {
//         _invoiceNumberController.clear();
//         _customerNameController.clear();
//
//         // التأكد من أن الحقول ليست فارغة
//         if (fromDate.isNotEmpty && toDate.isNotEmpty) {
//           try {
//             DateTime from = DateFormat('MM-dd-yyyy').parse(fromDate);
//             DateTime to = DateFormat('MM-dd-yyyy').parse(toDate);
//
//             filteredSalesList = salesList.where((sale) {
//               // التأكد من أن تاريخ الفاتورة صالح
//               try {
//                 DateTime saleDate =
//                     DateFormat('MM-dd-yyyy').parse(sale['doc_Date'].toString());
//                 return saleDate.isAfter(from.subtract(Duration(days: 1))) &&
//                     saleDate.isBefore(to.add(Duration(days: 1)));
//               } catch (e) {
//                 return false; // إذا كانت الفاتورة تحتوي على تاريخ غير صالح
//               }
//             }).toList();
//           } catch (e) {
//             print("Error parsing date: $e");
//             filteredSalesList = [];
//           }
//         } else {
//           // إذا كانت التواريخ غير مدخلة
//           filteredSalesList = salesList;
//         }
//       }
//
//       calculateTotals(); // تحديث الإجماليات عند التصفية
//     });
//   }
//
//   // حساب الإجماليات
//   void calculateTotals() {
//     totalNetPrice = filteredSalesList.fold(0.0,
//         (sum, sale) => sum + double.tryParse(sale['DocNetPrice'].toString())!);
//     totalDiscount = filteredSalesList.fold(
//         0.0, (sum, sale) => sum + double.tryParse(sale['DiscV'].toString())!);
//   }
//
//   // تحديد التاريخ
//   Future<void> _selectDate(
//       BuildContext context, TextEditingController controller) async {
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
//   // دالة لحذف الفاتورة من الـ API
//   Future<void> deleteSaleFromAPI(String invoiceNumber) async {
//     String? conn = CacheHelper.getData(key: "Conn_str");
//     if (conn == null) {
//       throw Exception("Connection string not found!");
//     }
//
//     String url =
//         "http://207.180.213.98:80/api/Select?proName=Api_DeleteSale&Params=[{ \"SerialUser\" : \"$invoiceNumber\" }]&Constr=$conn";
//
//     try {
//       var response = await http.delete(Uri.parse(url));
//       if (response.statusCode == 200) {
//         print("تم حذف الفاتورة بنجاح");
//         // عند نجاح الحذف من الـ API، يمكن تحديث الواجهة لتحديد أن الفاتورة تم حذفها
//         setState(() {
//           // حذف الفاتورة من القائمة المفلترة
//           filteredSalesList
//               .removeWhere((sale) => sale['SerialUser'] == invoiceNumber);
//
//           // إذا كنت ترغب في حذف الفاتورة من قائمة الفواتير الكاملة أيضًا
//           salesList.removeWhere((sale) => sale['SerialUser'] == invoiceNumber);
//
//           calculateTotals(); // تحديث الإجماليات بعد الحذف
//         });
//       } else {
//         print("فشل الحذف: ${response.statusCode}");
//       }
//     } catch (e) {
//       print("حدث خطأ أثناء الحذف: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Color(0xff415769),
//         title: Text("فواتير المبيعات الاونلاين",
//             style: TextStyle(
//                 fontSize: 15,
//                 color: Colors.white,
//                 fontWeight: FontWeight.w500)),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
//           onPressed: () {
//             Navigator.of(context)
//                 .pushReplacement(MaterialPageRoute(builder: (context) {
//               return HomeNewScreen();
//             }));
//           },
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
//         child: Column(
//           children: [
//             DropDownt(),
//             SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _dateFromController,
//                     decoration: InputDecoration(
//                       hintText: "التاريخ من",
//                       hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
//                       enabledBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       focusedBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       isCollapsed: true,
//                       contentPadding:
//                           EdgeInsets.symmetric(vertical: 15, horizontal: 10),
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.calendar_today),
//                         onPressed: () =>
//                             _selectDate(context, _dateFromController),
//                       ),
//                     ),
//                     readOnly: true,
//                   ),
//                 ),
//                 SizedBox(width: 10),
//                 Expanded(
//                   child: TextField(
//                     controller: _dateToController,
//                     decoration: InputDecoration(
//                       hintText: "التاريخ الي",
//                       hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
//                       enabledBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       focusedBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       isCollapsed: true,
//                       contentPadding:
//                           EdgeInsets.symmetric(vertical: 15, horizontal: 10),
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.calendar_today),
//                         onPressed: () =>
//                             _selectDate(context, _dateToController),
//                       ),
//                     ),
//                     readOnly: true,
//                   ),
//                 ),
//                 // زر الفلتر بجانب التاريخ
//                 IconButton(
//                   icon: Icon(Icons.search),
//                   onPressed: () => filterSales("date"),
//                 ),
//               ],
//             ),
//             SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _invoiceNumberController,
//                     decoration: InputDecoration(
//                       hintText: "رقم الفاتورة",
//                       hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
//                       enabledBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       focusedBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       isCollapsed: true,
//                       contentPadding:
//                           EdgeInsets.symmetric(vertical: 15, horizontal: 10),
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.search),
//                         onPressed: () => filterSales("invoice"),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: 10),
//                 Expanded(
//                   child: TextField(
//                     controller: _customerNameController,
//                     decoration: InputDecoration(
//                       hintText: "اسم العميل",
//                       hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
//                       enabledBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       focusedBorder: OutlineInputBorder(
//                           borderSide:
//                               BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
//                       isCollapsed: true,
//                       contentPadding:
//                           EdgeInsets.symmetric(vertical: 15, horizontal: 10),
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.search),
//                         onPressed: () => filterSales("customer"),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 20),
//             Expanded(
//               child: filteredSalesList.isNotEmpty
//                   ? ListView.builder(
//                       itemCount: filteredSalesList.length,
//                       itemBuilder: (context, index) {
//                         var sale = filteredSalesList[index];
//                         return Container(
//                           margin: EdgeInsets.only(bottom: 10),
//                           child: ListTile(
//                             isThreeLine: true,
//                             shape: RoundedRectangleBorder(
//                                 side: BorderSide(
//                                     color: Color(0xff2BA4C8), width: 0.5)),
//                             contentPadding: EdgeInsets.symmetric(
//                                 vertical: 10, horizontal: 10),
//                             title: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text("اسم العميل: ${sale['DealerName']}",
//                                     style: TextStyle(
//                                         fontSize: 14,
//                                         color: Color.fromARGB(255, 83, 82, 82),
//                                         fontFamily: "alex",
//                                         fontWeight: FontWeight.w500)),
//                                 IconButton(
//                                   icon: Icon(Icons.delete, color: Colors.red),
//                                   onPressed: () {},
//                                 ),
//                               ],
//                             ),
//                             subtitle: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Container(
//                                     padding: EdgeInsets.only(top: 12),
//                                     child: Text(
//                                         "الاجمالي: ${sale['DocNetPrice']}",
//                                         style: TextStyle(
//                                             fontSize: 14,
//                                             color:
//                                                 Color.fromARGB(255, 83, 82, 82),
//                                             fontFamily: "alex",
//                                             fontWeight: FontWeight.w500))),
//                                 Text("الخصم: ${sale['DiscV']}",
//                                     style: TextStyle(
//                                         fontSize: 14,
//                                         color: Color.fromARGB(255, 83, 82, 82),
//                                         fontFamily: "alex",
//                                         fontWeight: FontWeight.w500)),
//                               ],
//                             ),
//                             onTap: () {
//                               Navigator.of(context)
//                                   .push(MaterialPageRoute(builder: (context) {
//                                 return InvoiceDetails(
//                                   serialId: sale['SerialID'],
//                                   dealerName: sale['DealerName'],
//                                   disc: sale['DiscV'],
//                                   docNetPrice: sale['DocNetPrice'],
//                                   date: sale['doc_Date'],
//                                   agent: sale['AgentNameArabic'],
//                                 );
//                               }));
//                             },
//                           ),
//                         );
//                       },
//                     )
//                   : Center(
//                       child: Text("No sales found."),
//                     ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: BottomAppBar(
//         padding: const EdgeInsets.all(0),
//         height: 60,
//         color: Color(0xff009579),
//         child: Padding(
//           padding: const EdgeInsets.all(0),
//           child: Row(
//             children: [
//               Expanded(
//                   child: Container(
//                       color: Color(0xff415769),
//                       padding: EdgeInsets.only(right: 7, left: 7),
//                       alignment: Alignment.center,
//                       height: 60,
//                       child: Text("الاجمالي: $totalNetPrice",
//                           style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.white,
//                               fontFamily: "alex",
//                               fontWeight: FontWeight.w500)))),
//               Expanded(
//                 child: Container(
//                     color: Color(0xff009579),
//                     padding: EdgeInsets.only(right: 7, left: 7),
//                     alignment: Alignment.center,
//                     height: 60,
//                     child: Text("الخصم: $totalDiscount",
//                         style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.white,
//                             fontFamily: "alex",
//                             fontWeight: FontWeight.w500))),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await CacheHelper.init();
//   runApp(MaterialApp(
//     home: SalesScreen(),
//   ));
// }
