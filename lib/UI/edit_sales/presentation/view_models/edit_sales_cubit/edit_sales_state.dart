part of 'edit_sales_cubit.dart';

@immutable
abstract class EditSalesState {}

class EditSalesInitial extends EditSalesState {}

class GetOnlineBillsLoading extends EditSalesState {}

class GetOnlineBillsSuccess extends EditSalesState {
  final List<OnlineBillsModel> onlineBillsList;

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
  final List<OnlineBillsDetailsModel> onlineBillDetailsList;

  GetBillDetailsSuccess({required this.onlineBillDetailsList});
}

class GetBillDetailsFailure extends EditSalesState {
  final String errorMessage;

  GetBillDetailsFailure({required this.errorMessage});
}
