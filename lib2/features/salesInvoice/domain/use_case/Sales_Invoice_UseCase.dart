// ignore_for_file: non_constant_identifier_names, file_names

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitems_model.dart';
import 'package:pediaPOS/features/salesInvoice/domain/repos/SalesInvoiceRepo.dart';

class SalesInvoiceUseCase {
  final salesinvoiceRepo salesRepo;

  SalesInvoiceUseCase({required this.salesRepo});

  Future<List<SCTblItemsModel>> executeGetitemByName(String itemName) {
    return salesRepo.getitem(itemName);
  }

  Future<List<PosTblDealersModel>> executeGetDealerByName(String dealerName) {
    return salesRepo.getDealerByName(dealerName);
  }

  ExecuteBuildDtlinvoice(BuildContext context, int index) {
    return salesRepo.BulidInvoiceDtl(context, index);
  }

  ExecuteBuildHdrinvoice(BuildContext context, int index) {
    return salesRepo.BulidInvoiceHdr(context, index);
  }

  ExecuteGetItemByBarCode() {
    return salesRepo.getItemByBarCode();
  }
}
