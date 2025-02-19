// ignore_for_file: camel_case_types, file_names, avoid_types_as_parameter_names, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/dealersBalance_model.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';

import 'package:pediaPOS/helpers/Custom_Button.dart';
import 'package:pediaPOS/helpers/Custom_Search_TextFormField.dart';

class dealersBalanceDeatilBody extends StatefulWidget {
  const dealersBalanceDeatilBody({super.key});

  @override
  State<dealersBalanceDeatilBody> createState() => _dealersBalanceDeatilBodyState();
}

class _dealersBalanceDeatilBodyState extends State<dealersBalanceDeatilBody> {
  var controlerDealerName = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 10,
        centerTitle: true,
        title: const Text(
          " أرصدة العملاء",
          style: TextStyle(fontSize: 25),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(
            20.0,
          ),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
              //   const SizedBox(
              //     height: 20,
              //   ),
              //   const Text(
              //     " بحث باسم العميل او الموبيل",
              //     style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              //   ),
              //   const SizedBox(
              //     height: 20,
              //   ),
              // SizedBox(
              //         height: 50,
              //         child: TypeAheadField<DealersBalanceModel>(
              //           hideOnEmpty: true,
              //           hideOnSelect: true,
              //           hideWithKeyboard: true,
              //           hideOnUnfocus: true,
              //           controller: controlerDealerName,
              //           suggestionsCallback: (pattern) async {
              //             if (pattern.length > 1) {
              //               return await SQLiteDbProvider.db
              //                   .getDealersBalanceByName(pattern);
              //             } else {
              //               return [];
              //             }
              //           },
              //           builder: (context, controller, focusNode) {
              //             return Padding(
              //               padding: const EdgeInsets.symmetric(horizontal: 14),
              //               child: TextField(
              //                   textDirection: TextDirection.rtl,
              //                   controller: controller,
              //                   focusNode: focusNode,
              //                   autofocus: false,
              //                   decoration: const InputDecoration(
              //                       border: OutlineInputBorder(),
              //                       labelText: 'اسم العميل')),
              //             );
              //           },
              //           //   **************
              //           itemBuilder: (context, dealer) {
              //             final x = dealer;
              //             return ListTile(
              //               title: Text("${x.dealerName}  "),
              //             );
              //           },
              //           onSelected: (dealer) async {
              //             setState(() {
              //               // PriceSaleIdOfDealerSelected = dealer.salPriceID;
              //               // print(
              //               //     "PriceSaleIdOfDealerSelected=$PriceSaleIdOfDealerSelected");

              //               // controlerDealerName.text = dealer.dealerName;
              //               // FocusScope.of(context).unfocus();
              //               // GlobalVariables.hdr[0].dealerId = dealer.dealerID;
              //               // GlobalVariables.hdr[0].dealerIDSqlite =
              //               //     dealer.dealerIDSqlite;
              //               // GlobalVariables.hdr[0].dealerName =
              //               //     dealer.dealerName;
              //             });
              //           },
              //         ),
              //       ),
              //   const SizedBox(
              //     height: 20,
              //   ),
              //   Container(
              //     decoration: BoxDecoration(
              //       color: Colors.white,
              //       borderRadius: BorderRadius.circular(8),
              //     ),
              //     height: 50,
              //     width: double.infinity,
              //     child: const Center(
              //       child: Text(
              //         " نتيجة البحث",
              //         style:
              //             TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              //       ),
              //     ),
              //   ),
              //   const SizedBox(
              //     height: 60,
              //   ),
              //   Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: <Widget>[
              //       Expanded(
              //         child: CustomButon(
              //           text: ' اسم العميل من  البحث ',
              //           Height: 40,
              //         ),
              //       ),
              //       const Padding(
              //         padding: EdgeInsets.only(left: 5),
              //         child: Text(
              //           ':  أسم العميل',
              //           style: TextStyle(fontSize: 22),
              //         ),
              //       ),
              //     ],
              //   ),
              //   const SizedBox(
              //     height: 20,
              //   ),
              //   Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: <Widget>[
              //       Expanded(
              //         child: CustomButon(
              //           text: ' رقم الموبيل من  البحث ',
              //           Height: 40,
              //         ),
              //       ),
              //       const Padding(
              //         padding: EdgeInsets.only(left: 5),
              //         child: Text(
              //           ' :  الموبيل ',
              //           style: TextStyle(fontSize: 25),
              //         ),
              //       ),
              //     ],
              //   ),
              //   const SizedBox(
              //     height: 20,
              //   ),
              //   Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: <Widget>[
              //       Expanded(
              //         child: CustomButon(
              //           text: ' عنوان العميل من  البحث ',
              //           Height: 40,
              //         ),
              //       ),
              //       const Padding(
              //         padding: EdgeInsets.only(left: 5),
              //         child: Text(
              //           ' :   العنوان ',
              //           style: TextStyle(fontSize: 25),
              //         ),
              //       ),
              //     ],
              //   ),
              //   const SizedBox(
              //     height: 20,
              //   ),
              //   Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: <Widget>[
              //       Expanded(
              //         child: CustomButon(
              //           text: ' رصيد العميل من  البحث ',
              //           Height: 40,
              //         ),
              //       ),
              //       const Padding(
              //         padding: EdgeInsets.only(left: 5),
              //         child: Text(
              //           '  :  الرصيد ',
              //           style: TextStyle(fontSize: 25),
              //         ),
              //       ),
              //     ],
              //   ),
              //   const SizedBox(
              //     height: 20,
              //   ),
              ]),
        ),
      ),
    );
  }
}
