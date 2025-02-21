// ignore_for_file: file_names, sort_child_properties_last, prefer_const_constructors

import 'package:flutter/material.dart';

import '../core/utils/network/cache_helper.dart';


class Testing extends StatefulWidget {
  const Testing({super.key});

  @override
  State<Testing> createState() => _TestingState();
}

class _TestingState extends State<Testing> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return Container();
            },
          );
        },
        child: const Icon(Icons.add_box),
      ),
    );
  }
}

Widget saveInvoiceDialog(
    {required BuildContext context,
      required Function() printEvent,
      required Function() whatsEvent,
      required Function() finishEvent,
      required String invoiceNum}) {
  return AlertDialog(
    title: Text(
      textDirection: TextDirection.rtl,
      "   تم حفظ الفاتورة رقم  $invoiceNum",
      style: const TextStyle(fontSize: 20),
    ),
    actions: <Widget>[
      Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CacheHelper.getData(key: 'prmPrintSales') == true ? TextButton(
              child:   const Text("طباعة"),
              onPressed: printEvent,
            ) : SizedBox(),
            TextButton(
                child: Text(" WhatsApp أرسال عبر "), onPressed: whatsEvent),
          ],
        ),
        TextButton(
          onPressed: finishEvent,
          child: const Text("إنهاء")
        )
      ])
    ],
  );
}
