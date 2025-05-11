// ignore_for_file: file_names, non_constant_identifier_names

import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMony.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pr_TblTransMonyDtl.dart';

import '../Data/Models/SQLiteModels/pos_tblcommodity_dtl_model.dart';
import '../Data/Models/SQLiteModels/pos_tblcommodity_model.dart';
import '../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../Data/Models/SQLiteModels/pos_tblsales_model.dart';

class GlobalVariables {
  static List<PosTblSalesDtlModel> dtl = [];
  static List<PosTblSalesModel> hdr = [];
  static List<PosTblCommodityDtlModel> dtlorder = [];
  static List<PosTblCommodityModel> hdrorder = [];
  static List<PosTblSalesDtlModel> dtlReturn = [];
  static List<PosTblSalesModel> hdrReturn = [];
  static List<PosTblSalesDtlModel> dtlPriceOrder = [];
  static List<PosTblSalesModel> hdrPriceOrder = [];
  static List<PosTblTransMoneyDtlModel> dtlCatchReceipt = [];
  static List<PosTblTransMoneyModel> hdrCatchReceipt = [];
  static List<PosTblTransMoneyDtlModel> dtlExpenseReceipt = [];
  static List<PosTblTransMoneyModel> hdrExpanseReceipt = [];
  static int defaultPriceId = 0;
}
