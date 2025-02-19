import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:pediaPOS/UI/S/read_invoice_offline.dart';
import 'package:pediaPOS/UI/S/read_invoice_online.dart';
import 'package:pediaPOS/UI/Sales/read_invoices_header_offline.dart';
import 'package:pediaPOS/UI/Sales/read_invoices_header_online.dart';

class InvoicesDownt1 extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return Invoices();
  }
}

class Invoices extends State<InvoicesDownt1> {
  final List<String> items = [
    'الفواتير المرسله',
    'الفواتير الغير مرسله',
  ];
  String? selectedValue;
  var teller = "الفواتير المرسله";

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(width: 0.5, color: Colors.black54),
        borderRadius: BorderRadius.circular(5)
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          isExpanded: true,
          style: TextStyle(fontSize: 13.5, color: Colors.black),
          hint: Text(
            'الفواتير المرسله',
            style: TextStyle(
                fontSize: 13.5,
                color: Colors.black54,
                fontFamily: "alex",
                fontWeight: FontWeight.w500
            ),
          ),
          items: items
              .map((String item) => DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: const TextStyle(
                  fontSize: 13.5,
                  fontFamily: "alex",
                  color: Colors.black54,
                  fontWeight: FontWeight.w500
              ),
            ),
          ))
              .toList(),
          value: selectedValue,
          onChanged: (String? value) {
            setState(() {
              selectedValue = value;
            });

            if (value == 'الفواتير المرسله') {
              Navigator.of(context).push(MaterialPageRoute(builder: (context){
                return SalesDataOnline();
              }));
              print('الفواتير المرسله');
            } else if (value == 'الفواتير الغير مرسله') {
              Navigator.of(context).push(MaterialPageRoute(builder: (context){
                return SalesDataOffline();
              }));
              print('الفواتير الغير المرسله');

            }
          },
          buttonStyleData: const ButtonStyleData(
            padding: EdgeInsets.symmetric(horizontal: 5),
            height: 46,
            width: 140,
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 40,
          ),
        ),
      ),
    );
  }
}


