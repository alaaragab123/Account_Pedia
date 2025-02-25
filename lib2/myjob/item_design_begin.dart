// ignore_for_file: sort_child_properties_last, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:rflutter_alert/rflutter_alert.dart';

Widget itemCardDesign({Image? image, String? title}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
    child: Container(
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black26,width: 1),
          borderRadius: BorderRadius.circular(5)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 45,
            width: 45,
            child: Padding(
                padding: const EdgeInsets.all(0),
                child: Center(child: image)),
          ),
          Padding(padding: EdgeInsets.only(top: 20)),
          Center(
            child: Text(
              title!,

              overflow: TextOverflow.ellipsis,
              style:
              const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400,fontFamily: "alex",color: Color.fromARGB(255, 83, 82, 82)),
            ),
          ),
        ],
      ),
    )
  );
}

Future<bool?> customAlert(context, String alertTitle, String alertContent) {
  return Alert(
    context: context,
    title: "تم بنجاح",
    desc: "تم الارسال بنجاح",
    image: Image.asset("assets/images/success.png"),
    buttons: [
      DialogButton(
        child: const Text(
          "OK",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        onPressed: () => Navigator.pop(context),
      ),
    ],
  ).show();
}

Widget saveInvoiceDialog(
    {required BuildContext context,
    required Function() printEvent,
    required Function() whatsEvent,
    required Function() finishEvent,
    required int Type,
    required String invoiceNum}) {
  return AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
    title: Text(
      textDirection: TextDirection.rtl,
      Type == 0 ? "عرض سعر " : " فاتورة مبيعات ",
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 17,fontFamily: "alex",fontWeight: FontWeight.w500),
    ),
    actions: <Widget>[
      Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              child: Text("طباعة",style: TextStyle(fontSize: 14.5,fontFamily: "alex"),),
              onPressed: printEvent,
            ),
            Expanded(child: Text('')),
            TextButton(
                child: Text(" WhatsApp أرسال عبر ",style: TextStyle(fontSize: 14.5,fontFamily: "alex")), onPressed: whatsEvent),
          ],
        ),
        Container(
          width: double.infinity,
          child: TextButton(onPressed: finishEvent, child: const Text("إنهاء",style: TextStyle(fontSize: 14.5,fontFamily: "alex"))),
        )
      ])
    ],
  );
}
