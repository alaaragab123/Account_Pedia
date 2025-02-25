// ignore_for_file: camel_case_types, file_names

import 'package:flutter/material.dart';

abstract class addDealerRepository {
   addCustomer(
      {required String username,
      required String userphone,
      required String useraddress,
      required String userTaxNumber,
      required String userCommercial,
     required BuildContext context
      });
}
