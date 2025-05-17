// ignore_for_file: camel_case_types, file_names, use_super_parameters

import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:pediaPOS/Data/API_Methods/sales_data.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMony.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMonyDtl.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/Globals/globalVariables.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';

class addExpenseScreen extends StatefulWidget {
  const addExpenseScreen({Key? key}) : super(key: key);

  @override
  addExpenseScreenState createState() => addExpenseScreenState();
}

enum Place { cash, credit }

class addExpenseScreenState extends State<addExpenseScreen> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    var userID = CacheHelper.getData(key: "User_ID");
    var agents = await SQLiteDbProvider.db.getAgent();
    AgentModel agent = agents[0];

    var x = await SQLiteDbProvider.db.getMaxCode(12);
    if (GlobalVariables.hdrExpanseReceipt.isEmpty) {
      PosTblTransMoneyModel hdr1 = PosTblTransMoneyModel(
        serialIdSqlite: x,
        payMethod: 1,
        userCreate: userID,
        docType: 12,
        createDate: DateTime.now().toString(),
        printCount: 0,
        crdAcc: 0,
        cheekDate: DateTime.now().toString(),
        serialID: 0,
        DocDate: DateTime.now().toString(),
        docCase: 0,
        refNo: x.toString(),
      );
      GlobalVariables.hdrExpanseReceipt.add(hdr1);

      setState(() {
        _place = Place.cash;
      });
    }
    if (GlobalVariables.dtlExpenseReceipt.isEmpty) {
      PosTblTransMoneyDtlModel dtl1 = PosTblTransMoneyDtlModel(
        serialId: 0,
        recId: 1,
        AccType: 1,
        serialIdSqlite: x,
        CrDbValue: 0,
        AgentID: agent.agentlID,
        InvType: 1,
      );
      GlobalVariables.dtlExpenseReceipt.add(dtl1);
    }
  }

  Place? _place;
  TextEditingController priceController = TextEditingController();
  TextEditingController reportController = TextEditingController();
  var Api = SalesData();

  void handleSelection(Place? value) {
    setState(() {
      _place = value;
    });
    if (value == Place.cash) {
      setState(() {
        GlobalVariables.hdrExpanseReceipt[0].payMethod = 1;
      });
    } else if (value == Place.credit) {
      setState(() {
        GlobalVariables.hdrExpanseReceipt[0].payMethod = 3;
      });
    }

    print("PayMethod=${GlobalVariables.hdrCatchReceipt[0].payMethod}");
  }

  var formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        elevation: 10,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: 21,
          ),
        ),
        title: const Text(
          "المصروفات",
          style: TextStyle(
            fontSize: 15,
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontFamily: "alex",
          ),
        ),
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
                Image.asset('assets/images/spending.png', width: 55, height: 55),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'نقدي',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xff415769),
                        fontFamily: "alex",
                      ),
                    ),
                    Radio(
                      activeColor: Colors.blue,
                      value: Place.cash,
                      groupValue: _place,
                      onChanged: handleSelection,
                    ),
                    SizedBox(width: 30),
                    const Text(
                      'بطاقة',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xff415769),
                        fontFamily: "alex",
                      ),
                    ),
                    Radio(
                      activeColor: Colors.blue,
                      value: Place.credit,
                      groupValue: _place,
                      onChanged: handleSelection,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextFormField(
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: "المبلغ",
                      suffixIcon: Icon(Icons.attach_money_outlined, color: Colors.black54),
                      hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff2BA4C8), width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff2BA4C8), width: 0.5),
                      ),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال المبلغ';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        print(value);
                        priceController.text = value;
                        GlobalVariables.dtlExpenseReceipt[0].CrDbValue = double.tryParse(value);
                        GlobalVariables.hdrExpanseReceipt[0].totValue = double.tryParse(value);
                      });
                    },
                    controller: priceController,
                  ),
                ),
                const SizedBox(height: 20),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextFormField(
                    controller: reportController,
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: "البيان",

                      suffixIcon: Icon(Icons.app_registration, color: Colors.black54),
                      hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff2BA4C8), width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff2BA4C8), width: 0.5),
                      ),
                      isCollapsed: true,

                      contentPadding: EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال البيان';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        GlobalVariables.hdrExpanseReceipt[0].note = value;
                        reportController.text = value;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                CustomButton(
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
                      bool result = await InternetConnectionChecker.instance.hasConnection;


                      if (result == true && checker_Connection_Mode == true) {
                        try {
                          await Api.transInsertMoney(
                            GlobalVariables.hdrExpanseReceipt,
                            GlobalVariables.dtlExpenseReceipt,
                          );

                          GlobalVariables.hdrExpanseReceipt.clear();
                          GlobalVariables.dtlExpenseReceipt.clear();
                          await init();

                          priceController.clear();
                          reportController.clear();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تمت العملية بنجاح'),
                              duration: Duration(seconds: 4),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          print("Error in API: $e");
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('لم تتم العملية'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } else {
                        try {
                          await SQLiteDbProvider.db.saveCatchReceipt(
                            hdr: GlobalVariables.hdrExpanseReceipt[0],
                            dtl: GlobalVariables.dtlExpenseReceipt[0],
                          );

                          GlobalVariables.dtlExpenseReceipt.clear();
                          await init();

                          priceController.clear();
                          reportController.clear();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تمت العملية بنجاح'),
                              duration: Duration(seconds: 4),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          print("Error in saving to DB: $e");
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('لم تتم العملية'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                  text: 'حفظ',
                  height: 45,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CustomButton extends StatelessWidget {
  final VoidCallback onTap;
  final String text;
  final double height;

  const CustomButton({
    Key? key,
    required this.onTap,
    required this.text,
    required this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Color(0xff2BA4C8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

