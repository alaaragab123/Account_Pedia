class UnitModel {
  final int unitId;
  final String unitNameAr;
  final String unitNameEn;
  final double unitPrice; // ✅ جعلناه `double` بدلًا من `double?`

  UnitModel({
    required this.unitId,
    required this.unitNameAr,
    required this.unitNameEn,
    required this.unitPrice, // ✅ مطلوب لضمان عدم وجود `null`
  });

  // ✅ تحويل بيانات الخريطة إلى كائن `UnitModel`
  factory UnitModel.fromMap(Map<String, dynamic> map) {
    return UnitModel(
      unitId: map['UnitId'] as int,
      unitNameAr: map['UnitNameAr'] as String,
      unitNameEn: map['UnitNameEn'] as String,
      unitPrice: (map['unitPrice'] ?? 0.0) is int
          ? (map['unitPrice'] as int).toDouble()
          : (map['unitPrice'] ?? 0.0) as double, // ✅ ضمان عدم وجود `null`
    );
  }

  // ✅ تحويل كائن `UnitModel` إلى خريطة لإدخالها في قاعدة البيانات
  Map<String, dynamic> toMap() {
    return {
      'UnitId': unitId,
      'UnitNameAr': unitNameAr,
      'UnitNameEn': unitNameEn,
      'unitPrice': unitPrice,
    };
  }
}

