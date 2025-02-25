// ignore_for_file: must_be_immutable, file_names, use_key_in_widget_constructors, non_constant_identifier_names

import 'package:flutter/material.dart';

class CustomButon extends StatelessWidget {
  CustomButon({this.onTap, required this.text, this.Height});
  VoidCallback? onTap;
  String text;
  double? Height;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xff5D8AA8),
          borderRadius: BorderRadius.circular(5),
        ),
        width: double.infinity,
        height: Height,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Text(
                text,
                style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  fontFamily: "alex"
                ),
              ),
              SizedBox(width: 8,),
              Icon(Icons.send,color: Colors.white,size: 21,),
            ],
          )
        ),
      ),
    );
  }
}
