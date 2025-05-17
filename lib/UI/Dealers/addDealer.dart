import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:contacts_service/contacts_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pediaPOS/Data/Models/agent_model.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/helpers/Custom_Button.dart';
import 'package:permission_handler/permission_handler.dart';

import 'maps_card_add_new_dealer.dart';
import 'view_models/get_location/get_location_cubit.dart';
import 'view_models/get_location/get_location_state.dart';

class addDealerScreen extends StatefulWidget {
  const addDealerScreen({
    Key? key,
  }) : super(key: key);

  @override
  addDealerScreenState createState() => addDealerScreenState();
}

class addDealerScreenState extends State<addDealerScreen> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    //   readTableData(String sql) async {
    //   Database? mydb = await database;
    //   var response = mydb?.rawQuery(sql);
    //   return response;
    // }
    var x =
        await SQLiteDbProvider.db.readTableData("SELECT * FROM SC_TblItems");
    print(x.toString());
  }

  var formKey = GlobalKey<FormState>();
  TextEditingController NameController = TextEditingController();
  TextEditingController PhoneController = TextEditingController();
  TextEditingController AddressController = TextEditingController();
  TextEditingController dealerCat = TextEditingController();
  TextEditingController dealerOwner = TextEditingController();

  TextEditingController CommercialRegisterController = TextEditingController();
  TextEditingController TaxNumberController = TextEditingController();
  SQLiteDbProvider db = SQLiteDbProvider();
  Future<void> _pickContact() async {
    if (await Permission.contacts.request().isGranted) {
      Contact? contact = await ContactsService.openDeviceContactPicker();
      if (contact != null && contact.phones!.isNotEmpty) {
        String phone = contact.phones!.first.value ?? '';

        // تنظيف الرقم من أي رموز ومسافات وعلامات اتجاه
        String cleanedPhone = phone
            .replaceAll(RegExp(r'\s+'), '') // يشيل المسافات
            .replaceAll('\u202B', '')        // يشيل رمز بداية نص RTL
            .replaceAll('\u202C', '')        // يشيل رمز نهاية نص RTL
            .replaceAll('+', '');             // لو حابة تشيلي علامة +

        setState(() {
          PhoneController.text = cleanedPhone;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("يجب السماح بالوصول إلى جهات الاتصال")),
      );
    }
  }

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
            )),
        title: const Text(
          " أضافة عميل جديد ",
          style: TextStyle(
              fontSize: 15.5,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontFamily: "alex"),
        ),
      ),
      body: BlocBuilder<GetLocationCubit, GetLocationState>(
        builder: (context, state) {
          return Form(
            key: formKey,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const SizedBox(
                      height: 30,
                    ),
                    Image.asset(
                      "assets/images/people.png",
                      width: 60,
                      height: 60,
                    ),
                    SizedBox(
                      height: 45,
                    ),
                    TextFormField(
                      controller: NameController,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "اسم العميل ",
                        suffixIcon: Icon(Icons.person_add_alt_1_outlined,
                            color: Colors.black54),
                        hintStyle:
                            TextStyle(fontSize: 14, color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        isCollapsed: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      controller: PhoneController,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "رقم الموبايل ",
                        suffixIcon: IconButton(
                          icon: Icon(Icons.mobile_friendly, color: Colors.black54),
                          onPressed: _pickContact, // هنا ربطناه
                        ),
                        hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        isCollapsed: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      controller: AddressController,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "العنوان",
                        suffixIcon: Icon(Icons.home, color: Colors.black54),
                        hintStyle:
                            TextStyle(fontSize: 14, color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        isCollapsed: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      controller: dealerCat,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "فئة العميل",
                        suffixIcon: Icon(Icons.account_circle_outlined, color: Colors.black54),
                        hintStyle:
                        TextStyle(fontSize: 14, color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        isCollapsed: true,
                        contentPadding:
                        EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      controller: dealerOwner,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "نشاط العميل",
                        suffixIcon: Icon(Icons.work_history_outlined, color: Colors.black54),
                        hintStyle:
                        TextStyle(fontSize: 14, color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        isCollapsed: true,
                        contentPadding:
                        EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      controller: CommercialRegisterController,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "السجل التجاري",
                        suffixIcon:
                            Icon(Icons.app_registration, color: Colors.black54),
                        hintStyle:
                            TextStyle(fontSize: 14, color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        isCollapsed: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    TextFormField(
                      controller: TaxNumberController,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "الرقم الضريبي",
                        suffixIcon:
                            Icon(Icons.app_registration, color: Colors.black54),
                        hintStyle:
                            TextStyle(fontSize: 14, color: Colors.black54),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2BA4C8), width: 0.5)),
                        isCollapsed: true,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    MapsCardAddNewAddress(),

                    CustomButon(
                      Height: 47,
                      text: " حفظ ",
                      onTap: () async {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return const Center(
                              child: CircularProgressIndicator(backgroundColor: Colors.red),
                            );
                          },
                        );
                        var agents = await SQLiteDbProvider.db.getAgent();
                        var x = await SQLiteDbProvider.db.getDealerSqlId();

                        print(
                            '${context.read<GetLocationCubit>().selectedLocation.latitude}');
                        print(
                            '${context.read<GetLocationCubit>().selectedLocation.longitude}');
                        if (agents.isNotEmpty) {
                          AgentModel agent = agents[0];
                          int res = await db.insertDataInTabl('''
                    INSERT INTO Pos_TblDealers 
                    (StoreId,AgentID,RegionID,DealerIDSqlite,DealerName,Mobile,Address,Segel,TaxCard,Latitude,Longitude,DealerOwner,DealerCat)
                    VALUES("${agents[0].branchID}","${agents[0].agentlID}","${agents[0].regionID}",${x},
                    "${NameController.text}","${PhoneController.text}","${AddressController.text}",
                    "${CommercialRegisterController.text}","${TaxNumberController.text}","${context.read<GetLocationCubit>().selectedLocation.latitude}","${context.read<GetLocationCubit>().selectedLocation.longitude}","${dealerOwner.text}","${dealerCat.text}") ''');
                          print("/////////////////Dealer-Added//////////////");
                          Navigator.pop(context);

                          AwesomeDialog(
                            context: context,
                            width: double.infinity,
                            dialogType: DialogType.success,
                            animType: AnimType.rightSlide,
                            btnCancelColor: const Color(0xffBF4F51),
                            btnOkColor: const Color(0xff5D8AA8),
                            body: Padding(
                              padding: EdgeInsets.only(top: 25),
                              child: Text(
                                'تم ارسال البيانات بنجاح',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontFamily: "alex",
                                    color: Color.fromARGB(255, 83, 82, 82)),
                              ),
                            ),
                            title: '',
                            btnOk: TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              style: TextButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5)),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 16),
                                backgroundColor: Color(0xff00957b),
                              ),
                              child: Text(
                                "OK",
                                style: TextStyle(
                                    fontSize: 15.5,
                                    fontFamily: "alex",
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                            desc: '',
                            btnOkOnPress: () {},
                          ).show();
                          NameController.clear();
                          PhoneController.clear();
                          CommercialRegisterController.clear();
                          TaxNumberController.clear();
                          AddressController.clear();
                          context
                              .read<GetLocationCubit>()
                              .getCurrentLocation(context);
                          print("/////////////////Data-Cleared//////////////");
                        }

                        //(DealerID INTEGER ,StoreId INTEGER,DealerCode TEXT,DealerName TEXT,
                        //GlRefID INTEGER,GlRefCode TEXT,DealerCat TEXT,SalPriceID INTEGER,PriceListID INTEGER,
                        //AllowCredit INTEGER,CreditLimit NUMERIC,AgentID INTEGER,RegionID
                        //INTEGER,Mobile Text,Address Text,Segel Text,TaxCard Text,DealerIDSqlite INTEGER

                        // print(" res ===== ${res}");
                        //  print(response);
                      },
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    //   TextButton(onPressed: (){}, child: Text('Test')),
                    //   CustomButon(
                    //   Height: 50,
                    // text: " read ",
                    //  onTap: () async {
                    //        List<Map> resp =
                    //       await db.readTableData('SELECT * FROM UserPerm');
                    //      print(resp);
                    //     },
                    //   )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
