class OnlineBillsDetailsModel {
  OnlineBillsDetailsModel({
    this.serialId,
    this.recId,
    this.serialIdSqlite,
    this.codeDtl,
    this.branchIdDtl,
    this.barCode,
    this.itemId,
    this.quantity,
    this.stockQuantity,
    this.unitId,
    this.convParm,
    this.itemCost,
    this.itemPrice,
    this.itemCprice,
    this.totalCost,
    this.discPDtl,
    this.discvDtl,
    this.totDiscDtl,
    this.totAddDtl,
    this.netPrice,
    this.invDistDisc,
    this.invDistTotDisc,
    this.invDistTotAdd,
    this.priceID,
    this.salesDtlNote,
    this.discPDtl2,
    this.discPDtl3,
    this.totAddDtl2,
    this.totAddDtl3,
    this.totalPrice,
    this.taxDtl1,
    this.taxDtl2,
    this.taxDtl3,
    this.taxDtlval1,
    this.taxDtlval2,
    this.taxDtlval3,
    this.itemName,
    this.unitName,
  });

  OnlineBillsDetailsModel.fromJson(dynamic json) {
    serialId = json['serialId'];
    recId = json['recId'];
    serialIdSqlite = json['serialIdSqlite'];
    codeDtl = json['codeDtl'];
    branchIdDtl = json['branchIdDtl'];
    barCode = json['barCode'];
    itemId = json['itemId'];
    quantity = json['quantity'];
    stockQuantity = json['stockQuantity'];
    unitId = json['unitId'];
    convParm = json['convParm'];
    itemCost = json['itemCost'];
    itemPrice = json['itemPrice'];
    itemCprice = json['itemCprice'];
    totalCost = json['totalCost'];
    discPDtl = json['discPDtl'];
    discvDtl = json['discvDtl'];
    totDiscDtl = json['totDiscDtl'];
    totAddDtl = json['totAddDtl'];
    netPrice = json['netPrice'];
    invDistDisc = json['invDistDisc'];
    invDistTotDisc = json['invDistTotDisc'];
    invDistTotAdd = json['invDistTotAdd'];
    priceID = json['priceID'];
    salesDtlNote = json['salesDtlNote'];
    discPDtl2 = json['discPDtl2'];
    discPDtl3 = json['discPDtl3'];
    totAddDtl2 = json['totAddDtl2'];
    totAddDtl3 = json['totAddDtl3'];
    totalPrice = json['totalPrice'];
    taxDtl1 = json['taxDtl1'];
    taxDtl2 = json['taxDtl2'];
    taxDtl3 = json['taxDtl3'];
    taxDtlval1 = json['taxDtlval1'];
    taxDtlval2 = json['taxDtlval2'];
    taxDtlval3 = json['taxDtlval3'];
    itemName = json['itemName'];
    unitName = json['unitName'];
  }
  int? serialId;
  int? recId;
  int? serialIdSqlite;
  String? codeDtl;
  int? branchIdDtl;
  String? barCode;
  int? itemId;
  double? quantity;
  int? stockQuantity;
  int? unitId;
  double? convParm;
  double? itemCost;
  double? itemPrice;
  double? itemCprice;
  double? totalCost;
  double? discPDtl;
  double? discvDtl;
  double? totDiscDtl;
  double? totAddDtl;
  double? netPrice;
  double? invDistDisc;
  double? invDistTotDisc;
  double? invDistTotAdd;
  int? priceID;
  String? salesDtlNote;
  double? discPDtl2;
  double? discPDtl3;
  double? totAddDtl2;
  double? totAddDtl3;
  double? totalPrice;
  double? taxDtl1;
  double? taxDtl2;
  double? taxDtl3;
  double? taxDtlval1;
  double? taxDtlval2;
  double? taxDtlval3;
  String? itemName;
  String? unitName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['serialId'] = serialId;
    map['recId'] = recId;
    map['serialIdSqlite'] = serialIdSqlite;
    map['codeDtl'] = codeDtl;
    map['branchIdDtl'] = branchIdDtl;
    map['barCode'] = barCode;
    map['itemId'] = itemId;
    map['quantity'] = quantity;
    map['stockQuantity'] = stockQuantity;
    map['unitId'] = unitId;
    map['convParm'] = convParm;
    map['itemCost'] = itemCost;
    map['itemPrice'] = itemPrice;
    map['itemCprice'] = itemCprice;
    map['totalCost'] = totalCost;
    map['discPDtl'] = discPDtl;
    map['discvDtl'] = discvDtl;
    map['totDiscDtl'] = totDiscDtl;
    map['totAddDtl'] = totAddDtl;
    map['netPrice'] = netPrice;
    map['invDistDisc'] = invDistDisc;
    map['invDistTotDisc'] = invDistTotDisc;
    map['invDistTotAdd'] = invDistTotAdd;
    map['priceID'] = priceID;
    map['salesDtlNote'] = salesDtlNote;
    map['discPDtl2'] = discPDtl2;
    map['discPDtl3'] = discPDtl3;
    map['totAddDtl2'] = totAddDtl2;
    map['totAddDtl3'] = totAddDtl3;
    map['totalPrice'] = totalPrice;
    map['taxDtl1'] = taxDtl1;
    map['taxDtl2'] = taxDtl2;
    map['taxDtl3'] = taxDtl3;
    map['taxDtlval1'] = taxDtlval1;
    map['taxDtlval2'] = taxDtlval2;
    map['taxDtlval3'] = taxDtlval3;
    map['itemName'] = itemName;
    map['unitName'] = unitName;
    return map;
  }
}
