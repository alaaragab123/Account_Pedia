import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:pediaPOS/UI/S/read_invoice_offline.dart';
import 'package:pediaPOS/UI/S/read_invoice_online.dart';

class DropDownt1 extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return Drop();
  }
}

class Drop extends State<DropDownt1> {
  final List<String> items = [
    'الفواتير الاونلاين',
    'الفواتير الاوفلاين',
  ];
  String? selectedValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(width: 0.5, color: Colors.black54),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          isExpanded: true,
          style: TextStyle(fontSize: 15, color: Colors.black),
          hint: Text(
            'الفواتير الاوفلاين',
            style: TextStyle(
              fontSize: 15,
              color: Colors.black,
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
                fontSize: 15,
                  fontFamily: "alex",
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

            if (value == 'الفواتير الاونلاين') {
              // Navigator.of(context).push(MaterialPageRoute(builder: (context){
              //   return SalesScreen();
              // }));
            } else if (value == 'الفواتير الاوفلاين') {
              Navigator.of(context).push(MaterialPageRoute(builder: (context){
                return SalesDataScreen();
              }));
            }
          },
          buttonStyleData: const ButtonStyleData(
            padding: EdgeInsets.symmetric(horizontal: 5),
            height: 50,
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

// صفحة بيانات متصلة
class ConnectedDataPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('بيانات متصله'),
      ),
      body: Center(
        child: Text('هذه صفحة البيانات المتصلة'),
      ),
    );
  }
}

// صفحة بيانات غير متصلة
class OfflineDataPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('بيانات غير متصله'),
      ),
      body: Center(
        child: Text('هذه صفحة البيانات غير المتصلة'),
      ),
    );
  }
}
