import 'package:dartz/dartz.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/online_bills_details_model.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/store_model.dart';

import '../../../../core/error/failure.dart';
import '../models/online_bills_model.dart';

abstract class EditSalesRepo {
  Future<Either<Failure, List<OnlineBillsModel>>> getOnlineBills({
    int? branchId,
    int? serialUser,
    int? dealerId,
    String? selectedDate,
  });

  Future<Either<Failure, List<StoreModel>>> getStores();
  Future<Either<Failure, List<OnlineBillsDetailsModel>>> getOnlineBillsDetails(
      {required int billId});
}
