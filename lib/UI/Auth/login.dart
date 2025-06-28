// ignore_for_file: use_super_parameters, use_build_context_synchronously, avoid_print

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Models/userData_Model.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/Data/components/custom_button.dart';
import 'package:pediaPOS/Data/components/displaysnackbar.dart';
import 'package:pediaPOS/core/utils/constants.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/theme/app_colors.dart';
import 'package:provider/provider.dart';

import '../homeNew.dart';

class LoginScreen extends StatefulWidget {
  static const route = "LoginScreen";

  LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController controllerUserName = TextEditingController();

  final TextEditingController controllerPassword = TextEditingController();

  bool isvisible = false;
  bool pass = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.only(left: 10.0, right: 10.0),
          child: Container(
            height: MediaQuery.of(context).size.height * 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                Image.asset(
                  'assets/images/tea.png',
                  width: 62,
                  height: 62,
                ),
                const SizedBox(
                  height: 40,
                ),
                TextFormField(
                  controller: controllerUserName,
                  textAlign: TextAlign.right,
                  style: TextStyle(fontFamily: "alex", fontSize: 16),
                  enableSuggestions: false, // يمنع الاقتراحات
                  autocorrect: false,       // يمنع التصحيح التلقائي
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: "اسم المستخدم",
                    prefixIcon: Icon(Icons.person_add_alt_1_outlined,
                        size: 22, color: Colors.black38),
                    hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
                    enabledBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
                    focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
                    isCollapsed: true,
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                TextFormField(
                  controller: controllerPassword,
                  textAlign: TextAlign.right,
                  style: TextStyle(fontFamily: "alex"),
                  obscureText: pass,
                  decoration: InputDecoration(
                    hintText: "كلمة السر",
                    prefixIcon: IconButton(
                        icon: pass == true
                            ? Icon(Icons.remove_red_eye,
                                size: 22, color: Colors.black38)
                            : Icon(Icons.remove_red_eye_outlined,
                                size: 22, color: Colors.black38),
                        onPressed: () {
                          if (pass == true) {
                            setState(() {
                              pass = false;
                            });
                          } else {
                            setState(() {
                              pass = true;
                            });
                          }
                        }),
                    hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
                    enabledBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
                    focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
                    isCollapsed: true,
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: 0, right: 0, top: 5, bottom: 5),
                  child: customElevatedButtonWithIcon(context,
                      radius: 5,
                      title: "",
                      leftIcon: Container(
                        width: MediaQuery.of(context).size.width * 0.75,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Text(
                              'تسجيل الدخول',
                              style: TextStyle(fontSize: 15),
                            ),
                            Padding(padding: EdgeInsets.only(right: 7)),
                            Icon(
                              Icons.send,
                              size: 20,color: Colors.white,
                            ),
                          ],
                        ),
                      ), function: () async {
                    final validationService =
                        Provider.of<UserProvider>(context, listen: false);
                    var response = await validationService.loginUser(
                        userName: controllerUserName.text,
                        password: controllerPassword.text);
                    switch (response) {
                      case 100:
                        displaySnackBar(context, "يرجي مراجعة البيانات ");
                        print("Check Server user and password");
                        break;
                      case 200:
                        validationService.listen();
                        UserModel response2 =
                            await validationService.userData.getUserProfile();
                        final localData = Provider.of<SQLiteDbProvider>(context,
                            listen: false);
                        int x = await localData.insertUserDataPerm(response2);
                        print("Value Of X = $x  ");
                        await localData.fillAgent();
                        await CacheHelper.saveData(
                            key: "Company_Name",
                            value: response2.companyNameAr);
                        await CacheHelper.saveData(
                            key: "POSMobileUpdate_Nam",
                            value: response2.posMobileUpdateDate);
                        await CacheHelper.saveData(
                            key: "Bransh",
                            value: response2.defBransh);
                        await CacheHelper.saveData(
                            key: "Change_Price",
                            value: response2.prmChangeSalesPrice);
                        await CacheHelper.saveData(
                            key: "AllowItemDiscount",
                            value: response2.prmAllowItemDiscount);
                        await CacheHelper.saveData(
                            key: AppConst.kUserId, value: response2.userID);
                        await CacheHelper.saveData(
                            key: "DefCompany",
                            value: response2.defCompany);
                        Navigator.pushReplacementNamed(
                            context, HomeNewScreen.route);

                        break;
                    }
                    return response;
                  },
                      color: AppColor.fillColor,
                      borderRadius: BorderRadius.circular(5),
                      backGroundColor: Color(0xff5D8AA8)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
