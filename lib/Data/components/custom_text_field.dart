// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget textField({hintText, icon, controller,Widget? precon ,bool appertext =false ,Function? onpressed , }) {
  return TextField(
    controller: controller,
    textAlign: TextAlign.right,
    textDirection: TextDirection.rtl,
    obscureText:appertext ,
    decoration: InputDecoration(
    
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: const BorderSide(color: Colors.grey),
      ),

      hintText: hintText,
      hintTextDirection: TextDirection.rtl,
      fillColor: Colors.white,
      hintStyle: GoogleFonts.tajawal(
        color: Colors.grey[500],
        fontSize: 18.0,
      ),


      prefixIcon:precon,
      contentPadding: const EdgeInsets.all(20),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.black, width: 2.0),
        borderRadius: BorderRadius.circular(10.0),
      ),
    ),
  );
}
