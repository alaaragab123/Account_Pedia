import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/Data/components/displaysnackbar.dart';
import 'package:pediaPOS/Data/components/navigator.dart';
import 'package:pediaPOS/UI/Auth/login.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ConnectionScreen extends StatelessWidget {
  ConnectionScreen({Key? key}) : super(key: key);
  var ConnStr;
  var connectionController = TextEditingController();
  var msg = "استفسار بخصوص الموبايل ابليكيشن";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Form(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                          child: Image.asset(
                        "assets/images/link.png",
                        width: 55,
                      )),
                      Padding(padding: EdgeInsets.only(top: 45)),
                      Text(
                        'Connection String',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 15.5,
                            color: Color(0xff5D8AA8)),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      TextFormField(
                        controller: connectionController,
                        enabled: true,
                        maxLines: 5,
                        decoration: InputDecoration(
                          contentPadding:
                              const EdgeInsets.fromLTRB(18.0, 10.0, 18.0, 10.0),
                          labelText: '',
                          labelStyle:
                              const TextStyle(fontStyle: FontStyle.italic),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                            borderSide: const BorderSide(
                              color: Color(0xff2BA4C8),
                              width: .5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                            borderSide: const BorderSide(
                              color: Color(0xff2BA4C8),
                              width: .5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Color(0xff5D8AA8),
                        ),
                        child: MaterialButton(
                          onPressed: () async {
                            final validationService = Provider.of<UserProvider>(
                                context,
                                listen: false);
                            ConnStr = decryptAES(connectionController.text);
                            var response =
                                await validationService.connectAPI(ConnStr);
                            print("response Call Back$response ");
                            switch (response) {
                              case 100:
                                displaySnackBar(
                                    context, "يرجي مراجعة البيانات ");
                                break;
                              case 200:
                                validationService.listen();
                                await CacheHelper.removeData(key: "Conn_str");
                                await CacheHelper.removeData(key: "db_Name");
                                print("all Data Cached is deleted");
                                await CacheHelper.saveData(
                                    key: "Conn_str", value: ConnStr);
                                String txt = ConnStr;
                                print(txt);

                                String db = ConnStr.substring(
                                    txt.indexOf('database=') +
                                        'database='.length,
                                    txt.indexOf(
                                        ';',
                                        txt.indexOf('database=') +
                                            'database='.length));
                                await CacheHelper.saveData(
                                    key: "db_Name", value: db);
                                var register = await validationService
                                    .mobRegister(ConnStr);
                                switch (register) {
                                  case 100:
                                    displaySnackBar(context,
                                        "التعامل مع الموبايل ابليكيشن غير مفعل من فضلك تواصل مع الدعم الفني");
                                    break;
                                  case 200:
                                    await SQLiteDbProvider.db
                                        .deleteAllDataInApp();
                                    AppNavigator.navigateTo(
                                        context, LoginScreen());
                                    break;
                                }
                                break;
                            }
                          },
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'اتصال',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 15),
                                ),
                                Padding(padding: EdgeInsets.only(right: 7)),
                                Icon(
                                  Icons.send,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ]),
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Padding(padding: EdgeInsets.only(top: 13)),
                            const Text(
                              'للتواصل مع الدعم الفني عبر الواتس :',
                              style: TextStyle(
                                  color: Color.fromARGB(255, 83, 82, 82),
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w500),
                              textDirection: TextDirection.rtl,
                            ),
                            Padding(padding: EdgeInsets.only(top: 13)),
                            TextButton(
                              style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 0, horizontal: 0)),
                              onPressed: () async => await launch(
                                  "https://wa.me/+201063554044?text=$msg"),
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text("+201063554044",
                                        style: TextStyle(
                                            fontSize: 15.5,
                                            color: Color(0xff008080))),
                                    Padding(padding: EdgeInsets.only(right: 6)),
                                    Icon(
                                      Icons.perm_phone_msg_outlined,
                                      size: 21,
                                      color: Color(0xff008080),
                                    )
                                  ]),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 0, horizontal: 0)),
                              onPressed: () async => await launch(
                                  "https://wa.me/+201022830990?text=$msg"),
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      "+201022830990",
                                      style: TextStyle(
                                          fontSize: 15.5,
                                          color: Color(0xff008080)),
                                    ),
                                    Padding(padding: EdgeInsets.only(right: 6)),
                                    Icon(
                                      Icons.perm_phone_msg_outlined,
                                      size: 21,
                                      color: Color(0xff008080),
                                    )
                                  ]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

decryptAES(encrypted) {
  var key = enc.Key.fromBase64('yE9tgqNxWcYDTSPNM+EGQw==');
  var iv = enc.IV.fromBase64('8PzGKSMLuqSm0MVbviaWHA==');
  var encrypter = enc.Encrypter(enc.AES(key));

  var decrypted =
      encrypter.decrypt(enc.Encrypted.fromBase64(encrypted), iv: iv);
  return decrypted;
}
