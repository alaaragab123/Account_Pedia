class PosPricesModel {
  int priceId;
  String priceDisc;
  bool saleDef;
  bool purDef;

  PosPricesModel({
    required this.priceId,
    required this.priceDisc,
    required this.saleDef,
    required this.purDef,
  });

  factory PosPricesModel.fromJson(Map<String, dynamic> json) {
    return PosPricesModel(
      priceId: json['PriceId'],
      priceDisc: json['PriceDisc'],
      saleDef: json['SaleDef']== "1" ?true :false,
      purDef: json['PurDef']== "1" ?true :false,
    );
  }
    @override
  String toString() {
    return "PosPricesModel( priceId: $priceId, priceDisc: $priceDisc,saleDef:$saleDef,purDef:$purDef,  ";
  }
}
