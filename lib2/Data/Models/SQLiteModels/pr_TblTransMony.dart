// ignore_for_file: public_member_api_docs, sort_constructors_first, non_constant_identifier_names
class PosTblTransMoneyModel {
  int? serialUser;
  int? docType;
  int? docDocNo;
  String cheekNo;
  String? cheekDate;
  num? totValue;
  int? payMethod;
  num? dbAcc;
  num? crdAcc;
  int? dealerId;
  String? refNo;
  int? userCreate;
  String? createDate;
  int? userMod;
  String? modDate;
  int? userPrint;
  String? printDate;
  int? printCount;
  String? DocDate;
  int? docCase;
  String? note;
  int? serialID;
  int? serialIdSqlite;
  int? dealerIDSqlite;
  String? tafqeet;
  String dealerName;
  PosTblTransMoneyModel({
         this.serialUser,
      this.docType=11,
      this.docDocNo,
      this.cheekNo="",
      this.cheekDate,
      this.totValue,
      this.payMethod =1,
      this.dbAcc,
      this.crdAcc,
      this.dealerId,
      this.refNo,
      this.userCreate,
      this.createDate,
      this.userMod,
      this.modDate,
      this.userPrint,
      this.printDate,
      this.printCount,
      this.DocDate,
      this.docCase,
      this.note ="",
      this.serialID,
      this.serialIdSqlite,
      this.dealerIDSqlite,
      this.tafqeet,
      this.dealerName ="",
  }

  );

  PosTblTransMoneyModel.fromJson(Map<String, dynamic> json)
      : serialUser = json['serialUser'],
        docType = json['docType'],
        docDocNo = json['docDocNo'],
        cheekNo = json['CheekNo'],
        cheekDate = json['CheekDate'],
        totValue = json['TotValue'],
        payMethod = json['PayMethod'],
        dbAcc = json['DbAcc'],
        crdAcc = json['CrdAcc'],
        dealerId = json['dealerId'],
        refNo = json['refNo'],
        userCreate = json['userCreate'],
        createDate = json['createDate'],
        userMod = json['userMod'],
        modDate = json['modDate'],
        userPrint = json['userPrint'],
        printDate = json['printDate'],
        printCount = json['printCount'],
        DocDate = json['docDate'],
        docCase = json['docCase'],
        note = json['note'],
        serialID = json['serialID'],
        serialIdSqlite = json['serialIdSqlite'],
        dealerIDSqlite = json['DealerIDSqlite'],
        dealerName = json['dealerName'],
        tafqeet = json['tafqeet'];

  Map<String, Object?> toMap() {
    return {
      'serialUser': serialUser,
      'docType': docType,
      'docDocNo': docDocNo,
      'CheekNo': cheekNo,
      'CheekDate': cheekDate,
      'TotValue': totValue,
      'PayMethod': payMethod,
      'DbAcc': dbAcc,
      'CrdAcc': crdAcc,
      'dealerId': dealerId,
      'refNo': refNo,
      'userCreate': userCreate,
      'createDate': createDate,
      'userMod': userMod,
      'modDate': modDate,
      'userPrint': userPrint,
      'printDate': printDate,
      'printCount': printCount,
      'DocDate': DocDate,
      'docCase': docCase,
      'note': note,
      'serialID': serialID,
      'serialIdSqlite': serialIdSqlite,
      'DealerIDSqlite': dealerIDSqlite,
      'tafqeet': tafqeet,
      'dealerName' :dealerName

    };
  }
}
