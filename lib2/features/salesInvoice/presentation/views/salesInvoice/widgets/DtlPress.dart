  // ignore_for_file: file_names

  import 'package:flutter/material.dart';


    Widget getGesture(int index, Widget x,{void Function()? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: x,
    );
  }