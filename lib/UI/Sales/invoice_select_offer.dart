import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pediaPOS/UI/S/read_invoice_offline.dart';
import 'package:pediaPOS/UI/S/read_invoice_online.dart';
import 'package:pediaPOS/UI/Sales/read_invoices_header_offline.dart';
import 'package:pediaPOS/UI/Sales/read_invoices_header_online.dart';
import 'package:pediaPOS/UI/Sales/stores_select.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/core/utils/constants.dart';

import '../../core/utils/network/cache_helper.dart';

class InvoicesDownt11 extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return Invoices();
  }
}

class Invoices extends State<InvoicesDownt11> {
  late String? selectedValue;

  @override
  void initState() {
    print(CacheHelper.getData(key: "ConnectionMode"));
    selectedValue =
    (CacheHelper.getData(key: "ConnectionMode") ?? false) == false
        ? items[1]
        : items[0];
    super.initState();
  }

  final List<String> items = [
    'الفواتير المرسله',
    'الفواتير الغير مرسله',
  ];
  var teller = "الفواتير المرسله";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
              border: Border.all(width: 0.5, color: Colors.black54),
              borderRadius: BorderRadius.circular(5)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isExpanded: true,
              style: TextStyle(fontSize: 13.5, color: Colors.black),
              items: items
                  .map((String item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: const TextStyle(
                      fontSize: 13.5,
                      fontFamily: "alex",
                      color: Colors.black54,
                      fontWeight: FontWeight.w500),
                ),
              ))
                  .toList(),
              value: selectedValue,
              onChanged: (String? value) {
                setState(() {
                  selectedValue = value;
                  if (selectedValue == items[0]) {
                    context.read<OfferSalesCubit>().billType = true;
                  } else {
                    context.read<OfferSalesCubit>().billType = false;

                    context.read<OfferSalesCubit>().branchId = null;
                  }
                });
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
        ),
        SizedBox(height: 10),
        Visibility(
            visible: context.read<OfferSalesCubit>().billType,
            child: StoresDropDown()),
      ],
    );
  }
}
