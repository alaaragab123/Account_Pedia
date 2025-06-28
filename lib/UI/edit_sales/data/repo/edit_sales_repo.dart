import 'package:dartz/dartz.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/online_bills_details_model.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/store_model.dart';

import '../../../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../../../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../../../core/error/failure.dart';
import '../models/delete_bill_model.dart';
import '../models/online_bills_model.dart';

abstract class EditSalesRepo {
  Future<Either<Failure, List<PosTblSalesModel>>> getOnlineBills({
    int? branchId,
    int? serialUser,
    int? dealerId,
    String? selectedDate,
  });

  Future<Either<Failure, List<StoreModel>>> getStores();
  Future<Either<Failure, List<PosTblSalesDtlModel>>> getOnlineBillsDetails(
      {required int billId});
  Future<Either<Failure, List<PosTblSalesDtlModel>>> getOnlineBillsDetailsReturnInvoice(
      {required int billId, required int companyId,});
  Future<Either<Failure, List<DeleteBillModel>>> deleteBill(
      {required int billId});
}
