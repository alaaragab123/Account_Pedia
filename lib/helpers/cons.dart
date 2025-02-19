// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';


Widget SaveInvoiceDialog(BuildContext context) {
  return AlertDialog(
    title: const Text(textDirection: TextDirection.rtl, "  تم حفظ الفاتورة رقم "),
    actions: <Widget>[
      Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              child: const Text("طباعة"),
              onPressed: () {},
            ),
            TextButton(
              child: const Text(" WhatsApp أرسال عبر "),
              onPressed: () {},
            ),
          ],
        ),
        TextButton(
          child: const Text("إنهاء"),
          onPressed: () {},
        )
      ])
    ],
  );
}
