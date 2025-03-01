// ignore_for_file: must_be_immutable, file_names, non_constant_identifier_names, use_key_in_widget_constructors, body_might_complete_normally_nullable

import 'package:flutter/material.dart';

class CustomFormTextField extends StatelessWidget {
  CustomFormTextField(
      {this.hintText,
      this.LabelText,
      this.KeypordType,
      this.textdirection,
      this.onChanged,
      this.onSubmit,
      this.ValidText,
      this.obscureText = false,
      this.controller,
      this.focusNode});
  Function(String)? onChanged;
    Function(String)? onSubmit;

  String? hintText;
  TextEditingController? controller;
  bool? obscureText;
  TextDirection? textdirection;
  String? LabelText;
  String? ValidText;
  TextInputType? KeypordType = TextInputType.text;
  FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode:  focusNode,
      obscureText: obscureText!,
      keyboardType: KeypordType,
      textDirection: textdirection,
      onFieldSubmitted: onSubmit,
      textAlign: TextAlign.right,
      validator: (data) {
        if (data!.isEmpty) {
          return ValidText;
        }
      },
      onChanged: onChanged,
      decoration: InputDecoration(
        alignLabelWithHint: true,
        hintText: hintText,
        labelText: LabelText,
        hintStyle: const TextStyle(
          color: Colors.white,
        ),
        labelStyle: const TextStyle(
          color: Colors.white,
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.white,
          ),
        ),
        border: const OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
