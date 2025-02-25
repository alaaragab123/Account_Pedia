import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'Data/Provider/user_provider.dart';
import 'Data/components/navigator.dart';
import 'UI/Auth/connection_screen.dart';
import 'UI/Auth/login.dart';
import 'UI/homeNew.dart';
import 'core/utils/network/cache_helper.dart';

class SplashScreen1 extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return SplashScreenState1();
  }
}

class SplashScreenState1 extends State<SplashScreen1> {
  Future<void> switchFirstPage(context) async {
    String? conn = await CacheHelper.getData(key: "Conn_str");
    if (conn == null) {
      AppNavigator.navigateTo(context, ConnectionScreen());
    } else {
      final validationService =
          Provider.of<UserProvider>(context, listen: false);
      var response = await validationService.connectAPI(conn);
      switch (response) {
        case 100:
          AppNavigator.navigateTo(context, ConnectionScreen());
          break;
        case 200:
          validationService.listen();
          int? userID = await CacheHelper.getData(key: "User_ID");
          if (userID == null) {
            AppNavigator.navigateTo(context, LoginScreen());
          } else {
            Navigator.pushReplacementNamed(context, HomeNewScreen.route);
          }
          break;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _navigateToHome();
    switchFirstPage(context);
  }

  // إضافة تأخير لعرض الشاشة لبعض الوقت قبل الانتقال
  _navigateToHome() async {
    await Future.delayed(Duration(seconds: 3));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ConnectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: TweenAnimationBuilder(
            duration: Duration(seconds: 3),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            builder: (context, double value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: value,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/images/splash.png",
                  height: 200,
                  width: 200,
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  'مرحبا بكم في بيديا',
                  style: TextStyle(
                      fontFamily: "alex",
                      fontWeight: FontWeight.bold,
                      fontSize: 25),
                )
              ],
            )),
      ),
    );
  }
}

class HomePage1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home Page")),
      body: Center(child: Text("Welcome to the Sales App")),
    );
  }
}
