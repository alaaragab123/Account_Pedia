import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:pediaPOS/UI/edit_sales/data/models/store_model.dart';
import 'package:pediaPOS/UI/edit_sales/data/repo/edit_sales_repo.dart';

import '../../../../Data/Models/SQLiteModels/pos_tblsales_dtl_model.dart';
import '../../../../Data/Models/SQLiteModels/pos_tblsales_model.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/dio_helper/dio_helper.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/utils/network/cache_helper.dart';
import '../models/delete_bill_model.dart';
import '../models/online_bills_details_model.dart';
import '../models/online_bills_model.dart';

class EditSalesRepoImp extends EditSalesRepo {
  @override
  Future<Either<Failure, List<PosTblSalesModel>>> getOnlineBills({
    int? branchId,
    int? serialUser,
    int? dealerId,
    String? selectedDate,
  }) async {
    try {
      // Initialize parameters with required values
      Map<String, dynamic> params = {
        "NUserID": "${await CacheHelper.getData(key: AppConst.kUserId)}",
        "NDocType": "2"
      };

      // Add optional parameters only if they are not null
      if (branchId != null) params["NBranchID"] = "$branchId";
      if (serialUser != null) params["NSerialUser"] = "$serialUser";
      if (dealerId != null) params["NDealerID"] = "$dealerId";
      if (selectedDate != null) params["DDocDate"] = "$selectedDate";

      // Print all possible cases
      print("Branch ID: ${branchId ?? 'Not Provided'}");
      print("Serial User: ${serialUser ?? 'Not Provided'}");
      print("Dealer ID: ${dealerId ?? 'Not Provided'}");
      print("Selected Date: ${selectedDate ?? 'Not Provided'}");
      print("Final Params: ${jsonEncode(params)}");

      String url = 'Select?proName=API_getSalesBills&Params=${jsonEncode([
            params
          ])}&Constr=${await CacheHelper.getData(key: AppConst.kConnStr)}';

      print("Final URL: $url");

      var result = await DioHelper.getData(url: url);

      List<dynamic> jsonData;
      if (result.data is String) {
        jsonData = jsonDecode(result.data);
      } else {
        jsonData = result.data;
      }

      List<PosTblSalesModel> bills =
          jsonData.map((json) => PosTblSalesModel.fromJson(json)).toList();

      return right(bills);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<StoreModel>>> getStores() async {
    try {
      Map<String, dynamic> params = {
        "NUserID": "${await CacheHelper.getData(key: AppConst.kUserId)}",
      };

      String url = 'Select?proName=API_getStores&Params=${jsonEncode([
            params
          ])}&Constr=${await CacheHelper.getData(key: AppConst.kConnStr)}';

      print("Final URL: $url");

      var result = await DioHelper.getData(url: url);

      List<dynamic> jsonData;
      if (result.data is String) {
        jsonData = jsonDecode(result.data);
      } else {
        jsonData = result.data;
      }

      List<StoreModel> stores =
          jsonData.map((json) => StoreModel.fromJson(json)).toList();

      return right(stores);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PosTblSalesDtlModel>>> getOnlineBillsDetails(
      {required int billId}) async {
    try {
      Map<String, dynamic> params = {
        "NSerialID": "$billId",
      };

      String url = 'Select?proName=API_getSalesBillsDtl&Params=${jsonEncode([
            params
          ])}&Constr=${await CacheHelper.getData(key: AppConst.kConnStr)}';

      print("Final URL: $url");

      var result = await DioHelper.getData(url: url);

      List<dynamic> jsonData;
      if (result.data is String) {
        jsonData = jsonDecode(result.data);
      } else {
        jsonData = result.data;
      }

      List<PosTblSalesDtlModel> stores = jsonData
          .map((json) => PosTblSalesDtlModel.fromJson(json))
          .toList();

      return right(stores);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }


  @override
  Future<Either<Failure, List<PosTblSalesDtlModel>>> getOnlineBillsDetailsReturnInvoice(
      {required int billId , required int companyId,}) async {
    try {
      Map<String, dynamic> params = {
        "NSerialID": "$billId",
        "NCompanyID": "$companyId",
      };

      String url = 'Select?proName=API_Pos_TblSalesDtl_Select_Return&Params=${jsonEncode([
        params
      ])}&Constr=${await CacheHelper.getData(key: AppConst.kConnStr)}';

      print("Final URL: $url");

      var result = await DioHelper.getData(url: url);

      List<dynamic> jsonData;
      if (result.data is String) {
        jsonData = jsonDecode(result.data);
      } else {
        jsonData = result.data;
      }

      List<PosTblSalesDtlModel> stores = jsonData
          .map((json) => PosTblSalesDtlModel.fromJson(json))
          .toList();

      return right(stores);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DeleteBillModel>>> deleteBill(
      {required int billId}) async {
    try {
      Map<String, dynamic> params = {
        "NUserID" : "${await CacheHelper.getData(key: AppConst.kUserId)}",
        "NPrimaryKey": "$billId",
      };

      String url = 'Select?proName=Pos_TblSales_delete_&Params=${jsonEncode([
        params
      ])}&Constr=${await CacheHelper.getData(key: AppConst.kConnStr)}';

      print("Final URL: $url");

      var result = await DioHelper.getData(url: url);

      List<dynamic> jsonData;
      if (result.data is String) {
        jsonData = jsonDecode(result.data);
      } else {
        jsonData = result.data;
      }

      List<DeleteBillModel> stores = jsonData
          .map((json) => DeleteBillModel.fromJson(json))
          .toList();

      return right(stores);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }
}
