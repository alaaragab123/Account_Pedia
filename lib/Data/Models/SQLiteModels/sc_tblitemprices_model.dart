// ignore_for_file: prefer_if_null_operators

class SCTblItemPricesModel {
  num itemId;
  num branshId;
  num priceId;
  num itemPrice1;
  num itemDisc1;
  num addPrice;
  num itemPrice2;
  num itemDisc2;
  num itemPrice3;
  num itemDisc3;

  SCTblItemPricesModel({
    required this.itemId,
    required this.branshId,
    required this.priceId,
    required this.itemPrice1,
    required this.itemDisc1,
    required this.addPrice,
    required this.itemPrice2,
    required this.itemDisc2,
    required this.itemPrice3,
    required this.itemDisc3,
  });

  factory SCTblItemPricesModel.fromJson(Map<String, dynamic> json) {
    return SCTblItemPricesModel(
      itemId: json['ItemId'] == null ? 0.0 : json['ItemId'],
      branshId: json['BranshId'] == null ? 0.0 : json['BranshId'],
      priceId: json['PriceId'] == null ? 0.0 : json['PriceId'],
      itemPrice1: json['ItemPrice1'] == null ? 0.0 : json['ItemPrice1'],
      itemDisc1: json['ItemDisc1'] == null ? 0.0 : json['ItemDisc1'],
      addPrice: json['AddPrice'] == null ? 0.0 : json['AddPrice'],
      itemPrice2: json['ItemPrice2'] == null ? 0.0 : json['ItemPrice2'],
      itemDisc2: json['ItemDisc2'] == null ? 0.0 : json['ItemDisc2'],
      itemPrice3: json['ItemPrice3'] == null ? 0.0 : json['ItemPrice3'],
      itemDisc3: json['ItemDisc3'] == null ? 0.0 : json['ItemDisc3'],
    );
  }
}
