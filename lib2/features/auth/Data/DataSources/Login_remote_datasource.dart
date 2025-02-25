// ignore_for_file: file_names, avoid_print, unused_local_variable

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Models/userData_Model.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/Data/components/displaysnackbar.dart';
import 'package:pediaPOS/UI/homeNew.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/serviceshandler.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:provider/provider.dart';

abstract class LoginRemoteDataSource {
  userLoginExecute(String username, String password, context);
}

 class LoginRemoteDaraSourceImpl extends LoginRemoteDataSource {
  var conn = CacheHelper.getData(key: "Conn_str");
  late ServicesHandler servicesHandler;
  @override
  userLoginExecute(username, password, context) async {
    final validationService =
                      Provider.of<UserProvider>(context, listen: false);
                  var response = await validationService.loginUser(
                      userName: username,
                      password: password);
                  switch (response) {
                    case 100:
                      displaySnackBar(context, "يرجي مراجعة البيانات ");
                      print("Check Server user and password");
                      break;
                    case 200:
                      validationService.listen();
                      UserModel response2 =
                          await validationService.userData.getUserProfile(); 
                      final localData =Provider.of<SQLiteDbProvider>(context, listen: false);
                  int x =    await  localData.insertUserDataPerm(response2);
                  print("Value Of X = $x  ");
                      await localData.fillAgent();
                      await CacheHelper.saveData(
                          key: "Company_Name", value: response2.companyNameAr);
                      Navigator.pushReplacementNamed(
                          context, HomeNewScreen.route);
                          
                      break;
                  }
                  return response;
  }
}
