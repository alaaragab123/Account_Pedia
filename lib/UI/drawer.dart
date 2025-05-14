// ignore_for_file: use_super_parameters, unused_local_variable, unused_element

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/Data/components/navigator.dart';
import 'package:pediaPOS/Data/components/textGlobal.dart';
import 'package:pediaPOS/UI/Auth/About.dart';
import 'package:pediaPOS/UI/Auth/connection_screen.dart';
import 'package:pediaPOS/UI/Auth/login.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:pediaPOS/theme/app_colors.dart';
import 'package:provider/provider.dart';

import 'edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';

class NavigationDrawer extends StatefulWidget {
  const NavigationDrawer({Key? key}) : super(key: key);

  @override
  State<NavigationDrawer> createState() => _NavigationDrawerState();
}

class _NavigationDrawerState extends State<NavigationDrawer> {
  bool isSwitched = false;
  bool active = false;
  @override
  void initState() {
    super.initState();

    _loadSwitchState();
  }

  _loadSwitchState() async {
    setState(() {
      isSwitched = (CacheHelper.getData(key: "ConnectionMode") ?? false);
      print("isSwitchedValue=$isSwitched");
    });
  }

  // Save switch state to SharedPreferences
  void _saveSwitchState(bool value) async {
    CacheHelper.saveData(key: "ConnectionMode", value: value);
    context.read<EditSalesCubit>().billType = value;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, provider, child) {
        return Drawer(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(0)
          ),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 10,horizontal: 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(0),
              color: Color(0xff415769),

            ),
            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(padding: EdgeInsets.only(top: 25,right:0)),
                Center(child: Image.asset("assets/images/splash.png",color: AppColor.white,width: 140,height: 140,)),
                Padding(padding: EdgeInsets.only(top: 25)),


                // const Padding(
                //     padding: EdgeInsets.only(left: 20, right: 20),
                //     child: Divider(
                //       thickness: 2,
                //       color: AppColor.liteBlack,
                //     )),
                Padding(
                  padding: const EdgeInsets.only(left: 0, right:10,bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // const SizedBox(
                      //   width: 50,
                      // ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            'اسم الشركة :',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                                fontSize: 14.5,
                                fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            CacheHelper.getData(key: "Company_Name"),
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w400,
                              fontSize: 14.5,
                              fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 0, right: 10,top: 20,bottom: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // const SizedBox(
                      //   width: 50,
                      // ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            'قاعدة البيانات :',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                                fontSize: 14.5,
                                fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            CacheHelper.getData(key: "db_Name"),
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                                fontSize: 14.5,
                                fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 0, right: 0,bottom: 20),
                  child: Row(
                    children: [
                      // const SizedBox(
                      //   width: 50,
                      // ),
                      Column(
                        children: <Widget>[
                         Row(
                           children: [
                             Transform.scale(
                               scale:
                               0.7, // Adjust the scale factor to reduce the size
                               child: Switch(
                                 value: isSwitched,
                                 onChanged: (value) {
                                   setState(() {
                                     isSwitched = value;
                                     active = true;
                                     _saveSwitchState(value);
                                   });
                                   _saveSwitchState(value);
                                   var x =
                                   CacheHelper.getData(key: "ConnectionMode");
                                   print('ValueOfConnection= $x');
                                 },
                                 activeColor: Colors.blue,
                                 inactiveThumbColor: Colors.grey,
                                 inactiveTrackColor: Colors.grey.withOpacity(0.4),
                               ),
                             ),
                             AutoSizeText(
                               'حالة الاتصال :',
                               textAlign: TextAlign.center,
                               textDirection: TextDirection.rtl,
                               style: TextStyle(
                                 color: Colors.white,
                                 fontWeight: FontWeight.w400,
                                 fontSize: 14.5,
                               ),
                               maxLines: 1,
                             ),
                             Padding(padding: EdgeInsets.only(right: 9)),
                             Text(
                               isSwitched ? 'Online Mode' : 'Offline Mode',
                               style: const TextStyle(fontSize: 14.5,fontFamily: "alex",color: Colors.white),
                             ),
                           ],
                         )

                        ],
                      ),

                    ],
                  ),
                ),
                const Divider(
                  color: AppColor.white,
                  thickness: 1,
                ),
                createDrawerBodyItem(
                    context: context,
                    icon: Icons.perm_contact_calendar_rounded,
                    text: 'من نحن',
                    onTap: () {
                      AppNavigator.navigateTo(context, AboutScreen());
                    }),
                createDrawerBodyItem(
                    context: context,
                    icon: Icons.data_exploration_outlined,
                    text: 'تغيير قاعدة البيانات ',
                    onTap: () {
                      AppNavigator.navigateTo(context, ConnectionScreen());
                    }),
                CacheHelper.getData(key: "User_ID") != null
                    ? createDrawerBodyItem(
                        context: context,
                        icon: Icons.exit_to_app,
                        text: 'تسجيل الخروج',

                        onTap: () async{
                          CacheHelper.removeData(key: "User_ID");
                          final localData = Provider.of<SQLiteDbProvider>(context,
                              listen: false);
                          await localData.clearUserPerm();
                          Navigator.pushReplacementNamed(
                              context, LoginScreen.route);

                          provider.listen();

                        })
                    : const SizedBox(
                        width: 0,
                      ),

                SizedBox(height: 10,),

                Padding(
                  padding: const EdgeInsets.only(left: 0, right:10,bottom: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // const SizedBox(
                      //   width: 50,
                      // ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            'تاريخ الباك اند :',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                                fontSize: 14.5,
                                fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            CacheHelper.getData(key: "POSMobileUpdate_Nam") ?? '',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                                fontSize: 14.5,
                                fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),

                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(left: 0, right:10,bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // const SizedBox(
                      //   width: 50,
                      // ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            'تاريخ فيرجن الموبايل :',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                                fontSize: 14.5,
                                fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: AutoSizeText(
                            '13-05-2025',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                                fontSize: 14.5,
                                fontFamily: "alex"
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),

                    ],
                  ),
                ),


              ],
            ),
          ),
        );
      },
    );
  }
}

Widget createDrawerBodyItem(
    {required BuildContext context,
    required IconData icon,
    required String text,
    required GestureTapCallback onTap}) {
  return ListTile(
    contentPadding: EdgeInsets.only(right: 10),
    title: Row(
      // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        Icon(
          icon,
          color: Colors.white,
          size: 22,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 35.0),
          child: textGlobalWhiteBold16(context: context, text: text),
        ),
      ],
    ),
    onTap: onTap,
  );
}

Widget createDrawerHeader(BuildContext context) {
  return ListTile(
    title: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
      const Icon(
        Icons.person,
        color: Colors.black,
        size: 20,
      ),
      CacheHelper.getData(key: "User_ID") != null
          ? InkWell(
              onTap: () {
                // AppNavigator.navigateTo(context, Profile());
              },
              child: textGlobalBlackWhite25(
                  context: context, text: "حسابك الشخصي"))
          : InkWell(
              onTap: () {
                AppNavigator.navigateTo(context, LoginScreen());
              },
              child: textGlobalBlackWhite25(
                  context: context, text: "تسجيل الدخول"),
            ),
      const SizedBox(height: 20),
    ]),
  );
}
