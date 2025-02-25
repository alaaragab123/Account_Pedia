// ignore_for_file: prefer_if_null_operators

class SCTblItemPricesModel {
  num itemId;
  num branshId;
  num priceId;
  num itemPrice1;
  num itemDisc1;
  num addPrice;

  SCTblItemPricesModel({
    required this.itemId,
    required this.branshId,
    required this.priceId,
    required this.itemPrice1,
    required this.itemDisc1,
    required this.addPrice,
  });

  factory SCTblItemPricesModel.fromJson(Map<String, dynamic> json) {
    return SCTblItemPricesModel(
      itemId: json['ItemId'] == null ? 0.0 :json['ItemId'],
      branshId: json['BranshId'] == null ?0.0 : json['BranshId'],
      priceId: json['PriceId']== null ?0.0 :json['PriceId'],
      itemPrice1: json['ItemPrice1'] == null ? 0.0 : json['ItemPrice1'],
      itemDisc1: json['ItemDisc1'] == null ? 0.0 : json['ItemDisc1'],
      addPrice: json['AddPrice'] == null ? 0.0 : json['AddPrice'],
    );
  }
}
