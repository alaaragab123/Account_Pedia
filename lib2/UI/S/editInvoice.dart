// ignore_for_file: camel_case_types, file_names, use_super_parameters

import 'package:flutter/material.dart';

class editInvoiceScreen extends StatefulWidget {
  const editInvoiceScreen({
    Key? key,
  }) : super(key: key);
  @override
  editInvoiceScreenState createState() => editInvoiceScreenState();
}

class editInvoiceScreenState extends State<editInvoiceScreen> {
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
        child:const SingleChildScrollView(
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
