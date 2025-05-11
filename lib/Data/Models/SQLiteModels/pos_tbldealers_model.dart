class PosTblDealersModel {
  int dealerID;
  int storeId;
  String dealerCode;
  String dealerName;
  int glRefID;
  String glRefCode;
  String dealerCat;
  int salPriceID;
  int priceListID;
  bool allowCredit;
  double creditLimit;
  int agentID;
  int regionID;
  String mobile;
  String address;
  String segel;
  String taxCard;
  int dealerIDSqlite;
  int creditPeriod;
  int creditDays;
  String? longitude;
  String? latitude;
  String dealerOwner;

  PosTblDealersModel({
    required this.dealerID,
    required this.storeId,
    required this.dealerCode,
    required this.dealerName,
    required this.glRefID,
    required this.glRefCode,
    required this.dealerCat,
    required this.salPriceID,
    required this.priceListID,
    required this.allowCredit,
    required this.creditLimit,
    required this.agentID,
    required this.regionID,
    required this.mobile,
    required this.address,
    required this.segel,
    required this.taxCard,
    required this.dealerIDSqlite,
    required this.creditPeriod,
    required this.creditDays,
    required this.longitude,
    required this.latitude,
    required this.dealerOwner
  });

  PosTblDealersModel.fromJson(Map<String, dynamic> json)
      : dealerID = json['DealerID'] ?? 0,
        storeId = json['StoreId'] ?? 0,
        dealerCode = json['DealerCode'] ?? "",
        dealerName = json['DealerName'] ?? "",
        glRefID = json['GlRefID'] ?? 0,
        glRefCode = json['GlRefCode'] ?? "",
        dealerCat = json['DealerCat'] ?? "",
        salPriceID = json['SalPriceID'] ?? 0,
        priceListID = json['PriceListID'] ?? 0,
        allowCredit = json['AllowCredit'] == 1,
        creditLimit = json['CreditLimit']?.toDouble() ?? 0.0,
        agentID = json['AgentID'] ?? 0,
        regionID = json['RegionID'] ?? 0,
        mobile = json['Mobile'] ?? "",
        address = json['Address'] ?? "",
        segel = json['Segel'] ?? "",
        taxCard = json['TaxCard'] ?? "",
        dealerIDSqlite = json['DealerIDSqlite'] ?? 0,
        creditPeriod = json['CreditPeriod'] ?? 0,
        creditDays = json['CreditDays'] ?? 0,
        longitude = json['Longitude'] ?? '',
        latitude = json['Latitude'] ?? '',
        dealerOwner = json['DealerOwner'] ?? '';

  Map<String, Object?> toMap() {
    return {
      'DealerID': dealerID,
      'StoreId': storeId,
      'DealerCode': dealerCode,
      'DealerName': dealerName,
      'GlRefID': glRefID,
      'GlRefCode': glRefCode,
      'DealerCat': dealerCat,
      'SalPriceID': salPriceID,
      'PriceListID': priceListID,
      'AllowCredit': allowCredit,
      'CreditLimit': creditLimit,
      'AgentID': agentID,
      'RegionID': regionID,
      'Mobile': mobile,
      'Address': address,
      'Segel': segel,
      'TaxCard': taxCard,
      'DealerIDSqlite': dealerIDSqlite,
      'CreditPeriod': creditPeriod,
      'CreditDays': creditDays,
      'Longitude': longitude,
      'Latitude': latitude,
      'DealerOwner': dealerOwner,
    };
  }

  @override
  String toString() {
    return '''
          FillSearchModel(
              dealerID: $dealerID,
              storeId: $storeId,
              dealerCode: $dealerCode,
              dealerName: $dealerName,
              glRefID: $glRefID,
              glRefCode: $glRefCode,
              dealerCat: $dealerCat,
              salPriceID: $salPriceID,
              priceListID: $priceListID,
              allowCredit: $allowCredit,
              creditLimit: $creditLimit,
              agentID: $agentID,
              regionID: $regionID,
              mobile: $mobile,
              address: $address,
              segel: $segel,
              taxCard: $taxCard,
              dealerIDSqlite: $dealerIDSqlite,
              creditPeriod: $creditPeriod,
              creditDays: $creditDays,
              longitude: $longitude,
              latitude: $latitude,
              dealerOwner: $dealerOwner,
          )
         ''';
  }
}
