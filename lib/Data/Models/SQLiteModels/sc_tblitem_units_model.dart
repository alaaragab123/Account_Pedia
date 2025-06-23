class SCTblItemUnitsModel {
  int itemID;
  int unitId;
  int recId;
  double convParm;
  String unitName;

  SCTblItemUnitsModel({
    required this.itemID,
    required this.unitId,
    required this.recId,
    required this.convParm,
    required this.unitName,
  });

  factory SCTblItemUnitsModel.fromJson(Map<String, dynamic> json) {
    return SCTblItemUnitsModel(
      itemID: json['ItemID'] ?? 0,
      unitId: json['UnitId'] ?? 0,
      recId: json['RecId'] ?? 0,
      convParm: (json['ConvParm'] ?? 0.0).toDouble(),
      unitName: json['UnitName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ItemID': itemID,
      'UnitId': unitId,
      'RecId': recId,
      'ConvParm': convParm,
      'UnitName': unitName,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is SCTblItemUnitsModel &&
              runtimeType == other.runtimeType &&
              unitId == other.unitId &&
              itemID == other.itemID;

  @override
  int get hashCode => unitId.hashCode ^ itemID.hashCode;
}
