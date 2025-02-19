// ignore_for_file: file_names

class SalesModel {
  String serialUser;
  String dealerName;
  double disc;
  double docNetPrice;
  int serialID;
  var agent;
  var date;

  SalesModel({
    required this.serialUser,
    required this.dealerName,
    required this.disc,
    required this.docNetPrice,
    required this.serialID,
    required this.agent,
    required this.date,

});

  factory SalesModel.fromJson(Map<String, dynamic> json) {
    return SalesModel(
        serialUser: json['SerialUser'],
        dealerName: json['DealerName'],
        disc: json['DiscV'] == null ? 0.0 : json["DiscV"],
        docNetPrice: json['DocNetPrice'] == null ? 0.0 : json["DocNetPrice"],
        serialID: json['SerialID'],
        agent: json['AgentNameArabic'],
        date: json['doc_Date']);

  }
}
