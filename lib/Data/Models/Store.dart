class StoreModel {
  final int storeID;
  final String storeCode;
  final String storeName;

  StoreModel({
    required this.storeID,
    required this.storeCode,
    required this.storeName,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      storeID: json['StoreID'],
      storeCode: json['StoreCode'],
      storeName: json['StoreName'],
    );
  }
}
