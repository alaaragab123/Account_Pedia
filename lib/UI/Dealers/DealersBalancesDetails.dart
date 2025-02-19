// ignore_for_file: camel_case_types, file_names, avoid_types_as_parameter_names, non_constant_identifier_names, prefer_is_empty

import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/dealersBalance_model.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/helpers/Custom_Button.dart';
import 'package:provider/provider.dart';

class dealersBalances extends StatefulWidget {
  const dealersBalances({super.key});

  @override
  State<dealersBalances> createState() => _dealersBalancesState();
}

class _dealersBalancesState extends State<dealersBalances> {
  var controlerDealerName = TextEditingController();
  var controlerDealerMobile = TextEditingController();

  var controlerDealerAddress = TextEditingController();

  var controlerDealerBalance = TextEditingController();

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
// boxCashvalue= await SQLiteDbProvider.db.getBoxCashValue();
// print("boxCashvalue===$boxCashvalue");
// await SQLiteDbProvider.db.deleteTableData('BoxCash');
    // var c =
    //     await SQLiteDbProvider.db.readTableData('SELECT * FROM Pos_TblAgent');
    var v =
        await SQLiteDbProvider.db.readTableData('SELECT * FROM DealersBalance');
    print(v);

    // print(c[0]['stock_balance']);
    // setState(() {
    //   boxCashvalue = c[0]['stock_balance'];
    //   print("*******************************");
    //   print("boxCashvalue===$boxCashvalue");
    //   print("*******************************");
    // });
    //  var v=  SQLiteDbProvider.db.getBoxCashValue();
    // print('v ====${v.toString()}');
  }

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
          " أرصدة العملاء",
          style: TextStyle(fontSize: 15,color: Colors.white,fontWeight: FontWeight.w500,fontFamily: "alex"),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(
            0.0,
          ),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(height: 20,),
              Image.asset('assets/images/spending.png',width: 55,height: 55,),


                const SizedBox(
                  height: 20,
                ),
                Column(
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
                          if ( pattern.length > 1) {
                            return await SQLiteDbProvider.db
                                .getDealerByName(pattern);
                          } else {
                            return [];
                          }
                        },
                        builder: (context, controller, focusNode) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: TextFormField(
                                textDirection: TextDirection.rtl,
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 14.5),

                              decoration: InputDecoration(
                                hintText: "اسم العميل ",
                                suffixIcon: Icon(Icons.person_add_alt),
                                hintStyle: TextStyle(fontSize: 14,color: Colors.black54),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)
                                ),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Color(0xff2BA4C8),width: 0.5)

                                ),
                                isCollapsed: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 10),


                              ),),
                          );
                        },
                        //   **************
                        itemBuilder: (context, dealer) {
                          final x = dealer;
                          return ListTile(
                            title: Text(
                              "${x.dealerName}  ",
                              style: TextStyle(color: Colors.black),
                            ),
                          );
                        },
                        onSelected: (dealer) async {
                            if (CacheHelper.getData(key: "ConnectionMode") ==
                                true) {
                           final user =
                          Provider.of<UserProvider>(context, listen: false);
                                 await user.getUserprofile();

                              await SQLiteDbProvider.db
                                  .editDealersBalanceByIdFromServer(
                                      user.userState.data!.defCompany.toString()
                                          ,
                                      1,
                                      dealer.dealerCode);
                              List<DealersBalanceModel> model =
                                  await SQLiteDbProvider.db
                                      .getDealersBalanceByDealerId(
                                          dealer.dealerID);
                              setState(() {
                                controlerDealerName.text = model[0].dealerName;
                                controlerDealerBalance.text =
                                    model[0].balance.toString();
                                controlerDealerMobile.text = model[0].mobile;
                                controlerDealerAddress.text = model[0].address;
                              });
                            } else {
                              List<DealersBalanceModel> model =
                                  await SQLiteDbProvider.db
                                      .getDealersBalanceByDealerId(
                                          dealer.dealerID);
                              setState(() {
                                controlerDealerName.text = model[0].dealerName;
                                controlerDealerBalance.text =
                                    model[0].balance.toString();
                                controlerDealerMobile.text = model[0].mobile;
                                controlerDealerAddress.text = model[0].address;
                              });
                            }

                            // controlerDealerName.text = dealer.dealerName;
                            // controlerDealerBalance.text =
                            //     dealer.balance.toString();
                            // controlerDealerMobile.text = dealer.mobile;
                            // controlerDealerAddress.text = dealer.address;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),

                Table(
                  textDirection: TextDirection.rtl,
                  children: [
                    TableRow(
                        decoration: const BoxDecoration(
                            color: Color(0xff5D8AA8),
                            border: Border.symmetric(horizontal: BorderSide(color: Color(0xff5D8AA8),width: 0.5))
                        ),
                      children: [
                        Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('اسم العميل',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300,color: Colors.white),),),
                        Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('رقم الهاتف',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300,color: Colors.white),),),
                        Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('العنوان',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300,color: Colors.white),),),
                        Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('رصيد العميل',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300,color: Colors.white),),),

                      ]
                    ),
                    TableRow(
                        children: [
                          Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('${controlerDealerName.text}',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300),),),
                          Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('${controlerDealerMobile.text}',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300),),),
                          Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('${controlerDealerAddress.text}',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300),),),
                          Container(width: MediaQuery.of(context).size.width * 0.25,padding: EdgeInsets.only(top: 10,bottom: 10),child: Text('${controlerDealerBalance.text}',textAlign: TextAlign.center,style: TextStyle(fontSize: 14,fontFamily: "alex",fontWeight: FontWeight.w300),),),

                        ]
                    )
                  ],
                ),


              ]),
        ),
      ),
    );
  }
}
