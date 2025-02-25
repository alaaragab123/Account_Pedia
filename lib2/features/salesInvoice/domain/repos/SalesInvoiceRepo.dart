// ignore_for_file: file_names, camel_case_types, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitems_model.dart';

abstract class salesinvoiceRepo {
  Future<List<SCTblItemsModel>> getitem(String itemName);
  Future<List<PosTblDealersModel>> getDealerByName(String dealerName);
  BulidInvoiceDtl(BuildContext context, int index);
  BulidInvoiceHdr(BuildContext context, int index);
  Future getItemByBarCode();
}
