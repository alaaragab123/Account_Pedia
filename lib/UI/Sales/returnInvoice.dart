// ignore_for_file: file_names, camel_case_types, use_super_parameters

import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
class returnInvoiceScreen extends StatefulWidget {
  const returnInvoiceScreen({
    Key? key,
  }) : super(key: key);
  @override
  returnInvoiceScreenState createState() => returnInvoiceScreenState();
}

class returnInvoiceScreenState extends State<returnInvoiceScreen> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {}

  var formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: formKey,
        child: const  SingleChildScrollView(
          physics:  BouncingScrollPhysics(),
          child: Padding(
            padding:  EdgeInsets.all(20.0),
            child: Column(),
          ),
        ),
      ),
    );
  }
}
