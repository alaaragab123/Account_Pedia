class PosTblCommodityModel {
  int? serialUser;
  int docType;
  int? docOn;
  int? docOnID;
  int? docDocNo;
  int? dealerId;
  num docTotal;
  double discV;
  double discP;
  double totAdd;
  double totDisc;
  double totItemDisc;
  double docNetPrice;
  String? refNo;
  int? userCreate;
  String? createDate;
  int? agentId;
  int? userMod;
  String? modDate;
  int? userPrint;
  String? printDate;
  int? printCount;
  String? docDate;
  int? docCase;
  String? note;
  int? serialID;
  int serialIdSqlite;
  int dealerIDSqlite;
  String dealerName;
  double qnt;
  String tafqeet;

  PosTblCommodityModel({
    this.serialUser,
    this.docType = 6,
    this.docOn,
    this.docOnID,
    this.docDocNo,
    this.dealerId,
    this.docTotal = 0.0,
    this.discV = 0.0,
    this.discP = 0.0,
    this.totAdd = 0.0,
    this.totDisc = 0.0,
    this.totItemDisc = 0.0,
    this.docNetPrice = 0.00,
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
    required this.serialIdSqlite,
    this.dealerIDSqlite = 0,
    this.dealerName = "",
    this.qnt = 0.0,
    this.tafqeet = "",
  });

  PosTblCommodityModel.fromJson(Map<String, dynamic> json)
      : serialUser = json['serialUser'],
        docType = json['docType'],
        docOn = json['docOn'],
        docOnID = json['docOnID'],
        docDocNo = json['docDocNo'],
        dealerId = json['dealerId'],
        docTotal = json['docTotal'] ?? 0,
        discV = (json['discV'] ?? 0 as num).toDouble(),
        discP = (json['discP'] ?? 0 as num).toDouble(),
        totAdd = (json['totAdd'] ?? 0 as num).toDouble(),
        totDisc = (json['totDisc'] ?? 0 as num).toDouble(),
        totItemDisc = (json['totItemDisc'] ?? 0 as num).toDouble(),
        docNetPrice = (json['docNetPrice'] ?? 0 as num).toDouble(),
        refNo = json['refNo'],
        userCreate = json['userCreate'],
        createDate = json['createDate'],
        agentId = json['agentId'],
        userMod = json['userMod'],
        modDate = json['modDate'],
        userPrint = json['userPrint'],
        printDate = json['printDate'],
        printCount = json['printCount'],
        docDate = json['docDate'],
        docCase = json['docCase'],
        note = json['note'],
        serialID = json['serialID'],
        serialIdSqlite = json['serialIdSqlite'] ?? 0,
        dealerIDSqlite = json['DealerIDSqlite'] ?? 0,
        dealerName = json['dealerName'],
        qnt = (json['qnt'] ?? 0 as num).toDouble(),
        tafqeet = "";

  Map<String, Object?> toMap() {
    return {
      'SerialUser': serialUser,
      'DocType': docType,
      'DocOn': docOn,
      'DocOnID': docOnID,
      'DocDocNo': docDocNo,
      'DealerId': dealerId,
      'DocTotal': docTotal,
      'DiscV': discV,
      'DiscP': discP,
      'TotAdd': totAdd,
      'TotDisc': totDisc,
      'TotItemDisc': totItemDisc,
      'DocNetPrice': docNetPrice,
      'RefNo': refNo,
      'UserCreate': userCreate,
      'CreateDate': createDate,
      'AgentId': agentId,
      'UserMod': userMod,
      'ModDate': modDate,
      'UserPrint': userPrint,
      'PrintDate': printDate,
      'PrintCount': printCount,
      'DocDate': docDate,
      'DocCase': docCase,
      'Note': note,
      'SerialID': serialID,
      'SerialIdSqlite': serialIdSqlite,
      'DealerIDSqlite': dealerIDSqlite,
      'DealerName': dealerName,
      'qnt': qnt,
      'tafqeet': tafqeet
    };
  }
}
