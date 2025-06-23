class StoreModel {
  StoreModel({
    this.storeID,
    this.storeCode,
    this.storeName,
  });

  StoreModel.fromJson(dynamic json) {
    storeID = json['StoreID'];
    storeCode = json['StoreCode'];
    storeName = json['StoreName'];
  }

  int? storeID;
  String? storeCode;
  String? storeName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['StoreID'] = storeID;
    map['StoreCode'] = storeCode;
    map['StoreName'] = storeName;
    return map;
  }
}
