

import 'package:flutter/material.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tblsales_model.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/data/models/delete_bill_model.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/data/models/store_model.dart';

@immutable
abstract class EditSalesState {}

class EditSalesInitial extends EditSalesState {}

class GetOnlineBillsLoading extends EditSalesState {}

class GetOnlineBillsSuccess extends EditSalesState {
  final List<PosTblSalesModel> onlineBillsList;

  GetOnlineBillsSuccess({required this.onlineBillsList});
}

class GetOnlineBillsFailure extends EditSalesState {
  final String errorMessage;

  GetOnlineBillsFailure({required this.errorMessage});
}

// get stores
class GetStoresLoading extends EditSalesState {}

class GetStoresSuccess extends EditSalesState {
  final List<StoreModel> storesList;

  GetStoresSuccess({required this.storesList});
}

class GetStoresFailure extends EditSalesState {
  final String errorMessage;

  GetStoresFailure({required this.errorMessage});
}

// get bills details
class GetBillDetailsLoading extends EditSalesState {}

class GetBillDetailsSuccess extends EditSalesState {
  final List<PosTblSalesDtlModel> onlineBillDetailsList;

  GetBillDetailsSuccess({required this.onlineBillDetailsList});
}

class GetBillDetailsFailure extends EditSalesState {
  final String errorMessage;

  GetBillDetailsFailure({required this.errorMessage});
}
class GetOfflineBills extends EditSalesState {
  final List<PosTblSalesModel> offlineBillsList;

  GetOfflineBills({required this.offlineBillsList});
}

// delete bill
class DeleteBillLoading extends EditSalesState {}

class DeleteBillSuccess extends EditSalesState {
  final List<DeleteBillModel> deleteBillModel;

  DeleteBillSuccess({required this.deleteBillModel});
}

class DeleteBillFailure extends EditSalesState {
  final String errorMessage;

  DeleteBillFailure({required this.errorMessage});
}
