// ignore_for_file: file_names, camel_case_types, prefer_const_constructors_in_immutables, use_super_parameters

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/helpers/Custom_Button.dart';
import 'package:provider/provider.dart';

class boxBalanceScreen extends StatefulWidget {
  boxBalanceScreen({
    Key? key,
  }) : super(key: key);
  @override
  boxBalanceScreenState createState() => boxBalanceScreenState();
}

class boxBalanceScreenState extends State<boxBalanceScreen> {
  late double boxCashvalue = 0;
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
// boxCashvalue= await SQLiteDbProvider.db.getBoxCashValue();
// print("boxCashvalue===$boxCashvalue");
    // await SQLiteDbProvider.db.deleteTableData('Pos_TblSales');
    // await SQLiteDbProvider.db.deleteTableData('Pos_TblSalesDtl');
    print("Done*************Done**********");
    //  await SQLiteDbProvider.db
    //                             .deleteTableData("PR_TblTransMony");
    //                         await SQLiteDbProvider.db
    //                             .deleteTableData("PR_TblTransMonyDtl");

    var hdrdata=       await SQLiteDbProvider.db.readTableData('SELECT * FROM PR_TblTransMony');
    var dtlData=    await SQLiteDbProvider.db.readTableData('SELECT * FROM PR_TblTransMonyDtl');

    print("Done*************Done**********");
    print("$hdrdata");
    print("Done*************Done**********");
    print("$dtlData");

    print("Done*************Done**********");


    var c =
        await SQLiteDbProvider.db.readTableData('SELECT * FROM Pos_TblAgent');
    // var v =
    //     await SQLiteDbProvider.db.readTableData('SELECT * FROM DealersBalance');
    print('hdr///////////////////////');

    var hdr = await SQLiteDbProvider.db
        .readTableData('SELECT * FROM PR_TblTransMony');
    print(hdr);
    print('dtl///////////////////////');

    var dtl = await SQLiteDbProvider.db
        .readTableData('SELECT * FROM PR_TblTransMonyDtl');
    print(dtl);
    // print(v);

    print(c[0]['stock_balance']);
    setState(() {
      boxCashvalue = c[0]['stock_balance'];
      print("*******************************");
      print("boxCashvalue===$boxCashvalue");
      print("*******************************");
    });
    //  var v=  SQLiteDbProvider.db.getBoxCashValue();
    // print('v ====${v.toString()}');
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
        leading: IconButton(onPressed: (){
          Navigator.of(context).pop();
        }, icon: Icon(Icons.arrow_back,color: Colors.white,size: 21,)),
        title: const Text(
          " الصندوق",
          style: TextStyle(fontSize: 15,color: Colors.white,fontWeight: FontWeight.w500,fontFamily: "alex"),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(height: 25,),
              Center(child: Image.asset('assets/images/bag.png',width: 60,height: 60,)),
                  SizedBox(height: 35,),

          const Text(
                    "تحديث رصيد الصندوق",
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 14.5,color: Color.fromARGB(255, 83, 82, 82)),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.025,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Color(0xff5D8AA8),
                        borderRadius: BorderRadius.circular(5)
                      ),
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: Color(0xff5D8AA8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)
                          )
                        ),
                        onPressed: () async {
                          final localData = Provider.of<SQLiteDbProvider>(context,
                              listen: false);
                          await localData.fillAgent();
                          var c = await SQLiteDbProvider.db
                              .readTableData('SELECT * FROM Pos_TblAgent');
                          // var v =
                          //     await SQLiteDbProvider.db.readTableData('SELECT * FROM DealersBalance');
                          // print(v);

                          print(c[0]['stock_balance']);
                          setState(() {
                            boxCashvalue = c[0]['stock_balance'];
                            print("*******************************");
                            print("boxCashvalue===$boxCashvalue");
                            print("*******************************");
                          });
                        },
                        label: const Text(
                          'اضغط للتحديث',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5
                          ),
                        ),
                        icon: const Icon(
                          color: Colors.white,
                          Icons.checklist_sharp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.04,
              ),
              const Text(
                " رصيد الصندوق",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.5,color: Color.fromARGB(255, 83, 82, 82)),
              ),
              const SizedBox(
                height: 20,
              ),


              Container(
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: Color(0xff5D8AA8),
                ),
                padding: EdgeInsets.only(
                  top: 11,
                  bottom: 11
                ),
                child: Text("${boxCashvalue}",style: TextStyle(fontSize: 16,color: Colors.white),),
              )

            ],
          ),
        ),
      ),
    );
  }
}
