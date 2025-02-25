// ignore_for_file: use_super_parameters, use_build_context_synchronously, file_names
import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/components/custom_button.dart';
import 'package:pediaPOS/Data/components/custom_text_field.dart';

import 'package:pediaPOS/features/auth/Data/DataSources/Login_remote_datasource.dart';
import 'package:pediaPOS/theme/app_colors.dart';

class LoginScreenBody extends StatelessWidget {
  static const route = "LoginScreen";
  final TextEditingController controllerUserName = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();

  LoginScreenBody({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(
                height: 100,
              ),
              Container(
                height: 100.0,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: const DecorationImage(
                      image: AssetImage('assets/images/interface.png'),
                      fit: BoxFit.contain),
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: textField(
                    controller: controllerUserName,
                    icon: Icons.mobile_screen_share,
                    hintText: "اسم المستخدم"),
              ),
              const SizedBox(
                height: 10,
              ),
              Padding(
                  padding: const EdgeInsets.all(10),
                  child: textField(
                    controller: controllerPassword,
                    hintText: "كلمة السر",
                    icon: Icons.password,
                  )),
              const SizedBox(
                height: 10,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: customElevatedButtonWithIcon(context,
                    title: "تسجيل الدخول", function: () async {
                  LoginRemoteDaraSourceImpl loginRemoteDaraSourceImpl =
                      LoginRemoteDaraSourceImpl();
                  loginRemoteDaraSourceImpl.userLoginExecute(
                      controllerUserName.text,
                      controllerPassword.text,
                      context);
                },
                    height: 45,
                    color: AppColor.fillColor,
                    backGroundColor: AppColor.liteBlack),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
