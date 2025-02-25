import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart';
import 'package:pediaPOS/Data/API_Methods/Sales_data.dart';
import 'package:pediaPOS/Data/Models/SalesBillDtl_model.dart';
import 'package:pediaPOS/Data/Models/SalesBills_model.dart';
import 'package:pediaPOS/Data/Provider/providergeneralstate.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/network/cache_helper.dart';

class SalesProvider extends ChangeNotifier {
  late ProviderGeneralState<List<SalesModel>> salesState =
      ProviderGeneralState(waiting: true);
  late ProviderGeneralState<List<SalesDtlModel>> salesState2 =
      ProviderGeneralState(waiting: true);
  SalesData salesData = SalesData();
  bool isLoading = false;


  listen() {
    notifyListeners();
  }
  Future fetchHomeData({
    required String userId,
    required String fromDate,
    required String toDate,
  }) async {
    final Uri url = Uri.parse(
        'http://207.180.213.98:80/api/Select?proName=API_homeData&Params=[{"NUserID":$userId,"DfromDate":"$fromDate","DtoDate":"$toDate"}]&Constr=${CacheHelper.getData(key: 'Conn_str')}');

    try {
      var request = http.Request('GET', url);
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        print('scwehjcewhjcbehwjbchjewbvchjwvbhewvhw');
        List data = json.decode(await response.stream.bytesToString());
        print(data);
        return data;
      } else {
        print('Error: ${response.reasonPhrase}');
        return null;
      }
    } catch (e) {
      print('Exception: $e');
      return null;
    }
  }
  getSalesBills(String companyID, String dateFrom, String dateTo) async {
    List<SalesModel> getSales = [];
    setWaiting(salesState);
    getSales = await salesData.getSalesBills(companyID, dateFrom, dateTo);
    salesState = ProviderGeneralState(data: getSales, hasData: true);
    notifyListeners();
  }

  getSalesBillDtl(String serialID) async {
    List<SalesDtlModel> getSales = [];
    setWaiting(salesState);
    getSales = await salesData.getSalesBillDtl(serialID);
    salesState2 = ProviderGeneralState(data: getSales, hasData: true);
    notifyListeners();
  }

  void setWaiting(ProviderGeneralState providerGeneralState) {
    providerGeneralState = ProviderGeneralState(waiting: true);
  }
}
