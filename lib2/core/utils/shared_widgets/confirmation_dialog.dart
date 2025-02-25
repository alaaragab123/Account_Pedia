import 'package:flutter/material.dart';

void showExitDialog(BuildContext context , {required  void Function()? onPressedYes ,required  void Function()? onPressedNo }) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("تأكيد الخروج"),
      content: Text("هل تريد الخروج بدون حفظ؟"),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close the dialog first
           },
          child: Text("لا"),
        ),
        TextButton(
          onPressed:

            onPressedYes


          , // Exit app
          child: Text("نعم"),
        ),
      ],
    ),
  );
}
