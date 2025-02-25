// ignore_for_file: file_names

import 'dart:convert';

class DealersBalanceModel {
  int dealerID_;
  String dealerCode;
  String dealerName;
  double befDbVal;
  double befCrVal;
  double dbVal;
  double crVal;
  double balance;
  String mobile;
  String address;
  DateTime transMaxDate;
  double sumLastVal;
  int follow;
  int flowDay;
  dynamic logoPhoto;
  String regionNameArabic;
  double creditLimit;
  int dealerType;

  DealersBalanceModel({
    required this.dealerID_,
    required this.dealerCode,
    required this.dealerName,
    required this.befDbVal,
    required this.befCrVal,
    required this.dbVal,
    required this.crVal,
    required this.balance,
    required this.mobile,
    required this.address,
    required this.transMaxDate,
    required this.sumLastVal,
    required this.follow,
    required this.flowDay,
    required this.logoPhoto,
    required this.regionNameArabic,
    required this.creditLimit,
    required this.dealerType,
  });
   

   DealersBalanceModel.fromJson(Map<String, dynamic> json) :
        dealerID_= json['DealerID_']??0,
        dealerCode= json['dealerCode']??"",
        dealerName= json['dealerName']??json['DealerName'],
        befDbVal= json['befDbVal'] == null ? 0.0 : json["befDbVal"],
        befCrVal= json['befCrVal'] == null ? 0.0 : json["befCrVal"],
        dbVal= json['dbVal'] == null ? 0.0 : json["dbVal"],
        crVal= json['crVal'] == null ? 0.0 : json["crVal"],
        balance= json['balance'] == null ? 0.0 : json["balance"],
        mobile= json['mobile'] == null ? "" : json["mobile"],
        address= json['address'] == null ? "" : json["address"],
        transMaxDate= json['trans_MaxDate'] == null
            ? DateTime.now()
            : DateTime.parse(json["trans_MaxDate"]),
        sumLastVal= json['sumLastVal'] == null ? 0.0 : json["sumLastVal"],
        follow= json['follow']??0,
        flowDay= json['flowDay'] == null ? 0 : json["flowDay"],
        logoPhoto= json['logoPhoto'] == null
            ? ""
            : const Base64Decoder().convert(json["logoPhoto"]),
        regionNameArabic=
            json['regionNameArabic'] == null ? "" : json["regionNameArabic"],
        creditLimit= json['creditLimit'] == null ? 0.0 : json["creditLimit"],
        dealerType=json['dealerType']?? 0;
  

  Map<String, dynamic> toMap() {
    return {
      'dealerID_': dealerID_,
      'dealerCode': dealerCode,
      'dealerName': dealerName,
      'befDbVal': befDbVal,
      'befCrVal': befCrVal,
      'dbVal': dbVal,
      'crVal': crVal,
      'balance': balance,
      'mobile': mobile,
      'address': address,
      'transMaxDate': transMaxDate,
      'sumLastVal': sumLastVal,
      'follow': follow,
      'flowDay': flowDay,
      'logoPhoto': logoPhoto,
      'regionNameArabic': regionNameArabic,
      'creditLimit': creditLimit,
      'dealerType': dealerType,
    };
  }

  @override
  String toString() {
    return '''
          dealerBalance(
                      dealerID_: $dealerID_,
                      dealerCode: $dealerCode,
                      dealerName:$dealerName,
                      befDbVal:$befDbVal,
                      befCrVal:$befCrVal,
                      dbVal:$dbVal,
                      crVal:$crVal,
                      balance:$balance,
                      mobile:$mobile,
                      address:$address,
                      transMaxDate:$transMaxDate,
                      sumLastVal:$sumLastVal,
                      follow:$follow,
                      flowDay:$flowDay,
                      logoPhoto:$logoPhoto,
                      regionNameArabic:$regionNameArabic,
                      creditLimit:$creditLimit,
                      dealerType:$dealerType,

                      )
         ''';
  }

  void forEach(Future<Null> Function(dynamic dealer) param0) {}
}
