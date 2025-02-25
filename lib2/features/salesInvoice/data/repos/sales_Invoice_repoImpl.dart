// ignore_for_file: camel_case_types, implementation_imports, file_names, non_constant_identifier_names

import 'package:flutter/src/widgets/framework.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/sc_tblitems_model.dart';
import 'package:pediaPOS/features/salesInvoice/domain/repos/SalesInvoiceRepo.dart';

class salesInvoiceRepoImpl extends salesinvoiceRepo {
  @override
  BulidInvoiceDtl(BuildContext context, int index) {
    throw UnimplementedError();
  }

  @override
  BulidInvoiceHdr(BuildContext context, int index) {
    throw UnimplementedError();
  }

  @override
  Future<List<PosTblDealersModel>> getDealerByName(String dealerName) {
    throw UnimplementedError();
  }

  @override
  Future getItemByBarCode() {
    throw UnimplementedError();
  }

  @override
  Future<List<SCTblItemsModel>> getitem(String itemName) {
    throw UnimplementedError();
  }
}
