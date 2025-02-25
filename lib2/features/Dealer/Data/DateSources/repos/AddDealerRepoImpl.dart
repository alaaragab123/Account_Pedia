// ignore_for_file: file_names, camel_case_types

import 'package:flutter/material.dart';
import 'package:pediaPOS/features/Dealer/Data/DateSources/LocalDataSorce/addDealerLocalData.dart';
import 'package:pediaPOS/features/Dealer/Domain/repos/addDealerRepo.dart';

class addDealerRepoImpl extends addDealerRepository {
  final addDealerLocalDaraSource addDealerLocal;

  addDealerRepoImpl({required this.addDealerLocal});

  @override
  addCustomer(
      {required String username,
      required String userphone,
      required String useraddress,
      required String userTaxNumber,
      required String userCommercial,
      required BuildContext context}) {
    addDealerLocal.AddDealerExecute(
      username,
      userphone,
      userTaxNumber,
      userCommercial,
      useraddress,
      context,
    );
  }
}
