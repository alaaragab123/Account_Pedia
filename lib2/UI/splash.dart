// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/components/navigator.dart';
import 'package:pediaPOS/UI/Auth/connection_screen.dart';
import 'package:pediaPOS/UI/Auth/login.dart';
import 'package:pediaPOS/bluetooth_module/launch.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';

import 'homeNew.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  Future<void> switchFirstPage(context) async {
    String? conn = await CacheHelper.getData(key: "Conn_str");
    print("conn========$conn");
    int? userID = await CacheHelper.getData(key: "User_ID");
    print("userID========$userID");

    if (conn == null && userID==null) {
      AppNavigator.navigateTo(context, ConnectionScreen());
    } else if (conn != null && userID==null) {
      String? conn = await CacheHelper.getData(key: "Conn_str");
      // int? userID = await CacheHelper.getData(key: "User_ID");
    Navigator.pushReplacementNamed(context, LoginScreen.route);
      // final validationService =
      //     Provider.of<UserProvider>(context, listen: false);
      // var response = await validationService.connectAPI(conn);
      
      // switch (response) {
      //   case 100:
      //     AppNavigator.navigateTo(context, ConnectionScreen());
      //     break;
      //   case 200:
      //     // validationService.listen();
      //     int? userID = await CacheHelper.getData(key: "User_ID");
      //     if (userID == null) {
      //       AppNavigator.navigateTo(context, const LoginScreenAuth());
      //     } else {
      //       Navigator.pushReplacementNamed(context, HomeNewScreen.route);
      //     }
      //     break;
      // }
    }else{
      if (conn != null && userID != null) {
        Navigator.pushReplacementNamed(context, HomeNewScreen.route);
      }
    }
  }

  @override
  void initState() {
    Future.delayed(
        const Duration(
          seconds: 2,
        ), () {
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context){
            return ConnectionScreen();
          }));
      // return switchFirstPage(context);
    });

    // Future.delayed(
    //     const Duration(
    //       seconds: 2,
    //     ), () {
    //      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>
    //          switchFirstPage(context);
    //      ));
    //   // return switchFirstPage(context);
    // });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Container(
      height: MediaQuery.of(context).size.height,
      color: Colors.white,
      width: size.width,
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: Image.asset(
          'assets/images/interface.png',
          fit: BoxFit.fill,
        ),
      ),
    );
  }
}
