import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/online_bills_details_model.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/store_model.dart';

import '../../../../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../../../../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../../../../Globals/GlobalVariables.dart';
import '../../../../../core/utils/network/sqlite.dart';
import '../../../data/models/delete_bill_model.dart';
import '../../../data/models/online_bills_model.dart';
import '../../../data/repo/edit_sales_repo.dart';

part 'edit_sales_state.dart';

class EditSalesCubit extends Cubit<EditSalesState> {
  EditSalesCubit(this.editSalesRepo) : super(EditSalesInitial());
  final EditSalesRepo editSalesRepo;

  int? branchId;
  int? serialUser;
  int? dealerId;
  int? dealerIdSqlLite;
  String? selectedDate;

  bool billType = false;

  void getOnlineBills({
    int? branchId,
    int? serialUser,
    int? dealerId,
    String? selectedDate,
  }) async {
    emit(GetOnlineBillsLoading());
    var result = await editSalesRepo.getOnlineBills(
      branchId: branchId,
      serialUser: serialUser,
      dealerId: dealerId,
      selectedDate: selectedDate,
    );
    result.fold((fail) {
      debugPrint("error while get online bills ${fail.message}");
      emit(GetOnlineBillsFailure(
        errorMessage: fail.message,
      ));
    }, (onlineBillsList) {
      emit(GetOnlineBillsSuccess(onlineBillsList: onlineBillsList));
    });
  }

  void getOnlineBillsDetails({
    required int billId,
  }) async {
    emit(GetBillDetailsLoading());
    var result = await editSalesRepo.getOnlineBillsDetails(billId: billId);
    result.fold((fail) {
      debugPrint("error while get bill details ${fail.message}");
      emit(GetBillDetailsFailure(
        errorMessage: fail.message,
      ));
    }, (onlineBillDetailsList) {
      GlobalVariables.dtl =  onlineBillDetailsList;

      emit(GetBillDetailsSuccess(onlineBillDetailsList: onlineBillDetailsList));
    });
  }

  void getOnlineBillsDetailsReturnInvoice({
    required int billId,
    required int companyId,
  }) async {
    emit(GetBillDetailsLoading());
    var result = await editSalesRepo.getOnlineBillsDetailsReturnInvoice(billId: billId,companyId: companyId,);
    result.fold((fail) {
      debugPrint("error while get bill details ${fail.message}");
      emit(GetBillDetailsFailure(
        errorMessage: fail.message,
      ));
    }, (onlineBillDetailsList) {
      GlobalVariables.dtl =  onlineBillDetailsList;

      emit(GetBillDetailsSuccess(onlineBillDetailsList: onlineBillDetailsList));
    });
  }

  void clearBillsList() {
    emit(GetOnlineBillsSuccess(onlineBillsList: []));
    emit(GetOfflineBills(offlineBillsList: []));
  }

  void getStores() async {
    emit(GetStoresLoading());
    var result = await editSalesRepo.getStores();
    result.fold((fail) {
      debugPrint("error while get stores ${fail.message}");
      emit(GetStoresFailure(
        errorMessage: fail.message,
      ));
    }, (storesList) {
      emit(GetStoresSuccess(storesList: storesList));
    });
  }
  void deleteBill({    required int billId,
  }) async {
    emit(DeleteBillLoading());
    var result = await editSalesRepo.deleteBill(billId: billId);
    result.fold((fail) {
      debugPrint("error while get delete bill ${fail.message}");
      emit(DeleteBillFailure(
        errorMessage: fail.message,
      ));
    }, (deleteBillModel) {
      emit(DeleteBillSuccess(deleteBillModel: deleteBillModel));
    });
  }

  Future<void> getOfflineBillsWithSearch() async {
    final bills = await SQLiteDbProvider().getOfflineBills(
      dealerId: dealerId,
      dealerIDSqlite: dealerIdSqlLite,
      serialIdSqlite: serialUser,
      docDate: selectedDate,
    );

     emit(GetOfflineBills(offlineBillsList: bills));
  }
  Future<void> fetchOfflineBills() async {
    final bills = await SQLiteDbProvider().getOfflineBills(

    );

     emit(GetOfflineBills(offlineBillsList: bills));
  }

}
