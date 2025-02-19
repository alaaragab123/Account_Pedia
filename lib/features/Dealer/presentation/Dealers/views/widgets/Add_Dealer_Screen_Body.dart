// ignore_for_file: file_names, camel_case_types, use_super_parameters, non_constant_identifier_names, unused_local_variable, avoid_print, use_build_context_synchronously, unnecessary_brace_in_string_interps

import 'package:flutter/material.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/features/Dealer/Data/DateSources/LocalDataSorce/addDealerLocalData.dart';

import 'package:pediaPOS/helpers/Custom_Button.dart';
import 'package:pediaPOS/helpers/Custom_TextFormField.dart';

class AddDealerScreenBody extends StatefulWidget {
  const AddDealerScreenBody({
    Key? key,
  }) : super(key: key);
  @override
  addDealerScreenState createState() => addDealerScreenState();
}

class addDealerScreenState extends State<AddDealerScreenBody> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {}

  var formKey = GlobalKey<FormState>();
  TextEditingController NameController = TextEditingController();
  TextEditingController PhoneController = TextEditingController();
  TextEditingController AddressController = TextEditingController();
  TextEditingController CommercialRegisterController = TextEditingController();
  TextEditingController TaxNumberController = TextEditingController();
  SQLiteDbProvider db = SQLiteDbProvider();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 10,
        centerTitle: true,
        title: const Text(
          " أضافة عميل جديد ",
          style: TextStyle(fontSize: 25),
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
                const SizedBox(
                  height: 30,
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Text(
                      "  بيانات العميل ",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                CustomFormTextField(
                  controller: NameController,
                  hintText: "اسم العميل ",
                  textdirection: TextDirection.ltr,
                ),
                const SizedBox(
                  height: 20,
                ),
                CustomFormTextField(
                  controller: PhoneController,
                  hintText: "رقم الموبايل ",
                  textdirection: TextDirection.ltr,
                ),
                const SizedBox(
                  height: 20,
                ),
                CustomFormTextField(
                  controller: AddressController,
                  hintText: " العنوان ",
                  textdirection: TextDirection.ltr,
                ),
                const SizedBox(
                  height: 20,
                ),
                CustomFormTextField(
                  controller: CommercialRegisterController,
                  hintText: "السجل التجاري",
                  textdirection: TextDirection.ltr,
                ),
                const SizedBox(
                  height: 20,
                ),
                CustomFormTextField(
                  controller: TaxNumberController,
                  hintText: "الرقم الضريبي",
                  textdirection: TextDirection.ltr,
                ),
                const SizedBox(
                  height: 20,
                ),
                CustomButon(
                  Height: 50,
                  text: " حفظ ",
                  onTap: () async {
                    
                    addDealerLocalDaraSourceImpl addDealerImpl =
                        addDealerLocalDaraSourceImpl();
                    addDealerImpl.AddDealerExecute(
                            NameController.text,
                            PhoneController.text,
                            TaxNumberController.text,
                            CommercialRegisterController.text,
                            AddressController.text,
                            context)
                        .then((e) {
                      NameController.clear();
                      PhoneController.clear();
                      TaxNumberController.clear();
                      CommercialRegisterController.clear();
                      AddressController.clear();
                    });
                  },
                ),
                //  const   SizedBox(
                //         height: 10,
                //       ),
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
      ),
    );
  }
}
