import 'package:flutter/material.dart';
import 'package:pediaPOS/Globals/globalVariables.dart';
import 'package:pediaPOS/features/salesInvoice/presentation/views/salesInvoice/widgets/DtlPress.dart';

Widget buildDtl(BuildContext context, int index) {
  return SizedBox(
    height: 30,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          flex: 21,
          child: getGesture(
            index,
            Text(GlobalVariables.dtl[index].netPrice.toStringAsFixed(2),
                textAlign: TextAlign.center),
          ),
        ),
        Expanded(
          flex: 12,
          child: getGesture(
              index,
              Text(GlobalVariables.dtl[index].quantity.toStringAsFixed(2),
                  textAlign: TextAlign.center)),
        ),
        Expanded(
          flex: 17,
          child: getGesture(
            index,
            Text(GlobalVariables.dtl[index].itemPrice.toStringAsFixed(2),
                textAlign: TextAlign.center),
            onTap: () {},
          ),
        ),
        Expanded(
          flex: 45,
          child: getGesture(
              index,
              Text(GlobalVariables.dtl[index].itemName,
                  textAlign: TextAlign.center)),
        ),
      ],
    ),
  );
}
