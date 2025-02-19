class OnlineBillsModel {
  OnlineBillsModel({
    this.serialUser,
    this.docType,
    this.docOn,
    this.docOnID,
    this.payKind,
    this.docDocNo,
    this.dealerId,
    this.docTotal,
    this.discV,
    this.discP,
    this.totAdd,
    this.totDisc,
    this.totItemDisc,
    this.docNetPrice,
    this.docCash,
    this.refNo,
    this.userCreate,
    this.createDate,
    this.agentId,
    this.userMod,
    this.modDate,
    this.userPrint,
    this.printDate,
    this.printCount,
    this.docDate,
    this.docCase,
    this.note,
    this.serialID,
    this.serialIdSqlite,
    this.monyCash,
    this.dealerIDSqlite,
    this.dealerName,
    this.qnt,
    this.tafqeet,
  });

  OnlineBillsModel.fromJson(dynamic json) {
    serialUser = json['serialUser'];
    docType = json['docType'];
    docOn = json['docOn'];
    docOnID = json['docOnID'];
    payKind = json['payKind'];
    docDocNo = json['docDocNo'];
    dealerId = json['dealerId'];
    docTotal = json['docTotal'];
    discV = json['discV'];
    discP = json['discP'];
    totAdd = json['totAdd'];
    totDisc = json['totDisc'];
    totItemDisc = json['totItemDisc'];
    docNetPrice = json['docNetPrice'];
    docCash = json['docCash'];
    refNo = json['refNo'];
    userCreate = json['userCreate'];
    createDate = json['createDate'];
    agentId = json['agentId'];
    userMod = json['userMod'];
    modDate = json['modDate'];
    userPrint = json['userPrint'];
    printDate = json['printDate'];
    printCount = json['printCount'];
    docDate = json['docDate'];
    docCase = json['docCase'];
    note = json['note'];
    serialID = json['serialID'];
    serialIdSqlite = json['serialIdSqlite'];
    monyCash = json['monyCash'];
    dealerIDSqlite = json['dealerIDSqlite'];
    dealerName = json['dealerName'];
    qnt = json['qnt'];
    tafqeet = json['tafqeet'];
  }

  int? serialUser;
  int? docType;
  int? docOn;
  int? docOnID;
  int? payKind;
  int? docDocNo;
  int? dealerId;
  double? docTotal;
  double? discV;
  double? discP;
  double? totAdd;
  double? totDisc;
  double? totItemDisc;
  double? docNetPrice;
  double? docCash;
  String? refNo;
  int? userCreate;
  String? createDate;
  int? agentId;
  dynamic userMod;
  dynamic modDate;
  dynamic userPrint;
  dynamic printDate;
  dynamic printCount;
  String? docDate;
  int? docCase;
  String? note;
  int? serialID;
  int? serialIdSqlite;
  double? monyCash;
  int? dealerIDSqlite;
  String? dealerName;
  dynamic qnt;
  String? tafqeet;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['serialUser'] = serialUser;
    map['docType'] = docType;
    map['docOn'] = docOn;
    map['docOnID'] = docOnID;
    map['payKind'] = payKind;
    map['docDocNo'] = docDocNo;
    map['dealerId'] = dealerId;
    map['docTotal'] = docTotal;
    map['discV'] = discV;
    map['discP'] = discP;
    map['totAdd'] = totAdd;
    map['totDisc'] = totDisc;
    map['totItemDisc'] = totItemDisc;
    map['docNetPrice'] = docNetPrice;
    map['docCash'] = docCash;
    map['refNo'] = refNo;
    map['userCreate'] = userCreate;
    map['createDate'] = createDate;
    map['agentId'] = agentId;
    map['userMod'] = userMod;
    map['modDate'] = modDate;
    map['userPrint'] = userPrint;
    map['printDate'] = printDate;
    map['printCount'] = printCount;
    map['docDate'] = docDate;
    map['docCase'] = docCase;
    map['note'] = note;
    map['serialID'] = serialID;
    map['serialIdSqlite'] = serialIdSqlite;
    map['monyCash'] = monyCash;
    map['dealerIDSqlite'] = dealerIDSqlite;
    map['dealerName'] = dealerName;
    map['qnt'] = qnt;
    map['tafqeet'] = tafqeet;
    return map;
  }
}
