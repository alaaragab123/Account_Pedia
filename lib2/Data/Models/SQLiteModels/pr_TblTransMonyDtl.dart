// ignore_for_file: public_member_api_docs, sort_constructors_first, non_constant_identifier_names, file_names
class PosTblTransMoneyDtlModel {
  int? serialId;
  int? recId;
  int? serialIdSqlite;
  num? CrDbValue;
  int? AccType;
  int? AccId;
  int? DealerID;
  int? AgentID;
  var InvNo;
  num? InvPay;
  num? InvRest;
  String? Notices;
  int? InvType;
  String dealerName;

  PosTblTransMoneyDtlModel({
      this.serialId,
      this.recId,
      this.serialIdSqlite,
      this.CrDbValue=0.0,
      this.AccType,
      this.AccId,
      this.DealerID,
      this.AgentID,
      this.InvNo="",
      this.InvPay,
      this.InvRest,
      this.Notices,
      this.InvType,
      this.dealerName ="",
  });

  PosTblTransMoneyDtlModel.fromJson(Map<String, dynamic> json)
      : serialId = json['serialId'],
        recId = json['recId'],
        serialIdSqlite = json['serialIdSqlite'],
        CrDbValue = json['CrDbValue'],
        AccType = json['AccType'],
        AccId = json['AccId'],
        DealerID = json['DealerID'],
        AgentID = json['AgentID'],
        InvNo = json['InvNo'],
        InvPay = json['InvPay'],
        InvRest = json['InvRest'],
        Notices = json['Notices'],
        InvType = json['InvType'],
        dealerName = json['dealerName'];

  Map<String, Object?> toMap() {
    return {
      'serialId': serialId,
      'recId': recId,
      'serialIdSqlite': serialIdSqlite,
      'CrDbValue': CrDbValue,
      'AccType': AccType,
      'AccId': AccId,
      'DealerID': DealerID,
      'AgentID': AgentID,
      'InvNo': InvNo,
      'InvPay': InvPay,
      'InvRest': InvRest,
      'Notices': Notices,
      'InvType': InvType,
      'dealerName': dealerName,
    };
  }
}
